// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schema.dart';

// **************************************************************************
// Generator: _TypedSqlBuilder
// **************************************************************************

/// Extension methods for a [Database] operating on [PrimarySchema].
extension PrimarySchemaSchema on Database<PrimarySchema> {
  static final _$tables = [
    _$UserRow._$table,
    _$UserSession._$table,
    _$PackageLike._$table,
    _$AuditLogRecordRow._$table,
    _$AuditLogAssociation._$table,
    _$ConsentRow._$table,
    _$OutgoingEmailRow._$table,
    _$GlobalLockState._$table,
    _$ModerationCaseRow._$table,
    _$ModerationActionLog._$table,
    _$NeatTaskStatus._$table,
    _$PackageRow._$table,
    _$PackageUploader._$table,
    _$PackageVersionRow._$table,
    _$PackageVersionAssetRow._$table,
    _$PackageTombstone._$table,
    _$PackageDeletionRequest._$table,
    _$ReservedPackage._$table,
    _$DownloadCount._$table,
    _$PublisherRow._$table,
    _$PublisherMemberRow._$table,
    _$SecurityAdvisoryRow._$table,
    _$SecurityAdvisoryPackage._$table,
    _$Task._$table,
    _$TaskDependency._$table,
    _$TaskVersion._$table,
    _$TaskAbortedToken._$table,
  ];

  Table<UserRow> get users =>
      $ForGeneratedCode.declareTable(this, _$UserRow._$table);

  Table<UserSession> get userSessions =>
      $ForGeneratedCode.declareTable(this, _$UserSession._$table);

  Table<PackageLike> get packageLikes =>
      $ForGeneratedCode.declareTable(this, _$PackageLike._$table);

  Table<AuditLogRecordRow> get auditLogRecords =>
      $ForGeneratedCode.declareTable(this, _$AuditLogRecordRow._$table);

  Table<AuditLogAssociation> get auditLogAssociations =>
      $ForGeneratedCode.declareTable(this, _$AuditLogAssociation._$table);

  Table<ConsentRow> get consents =>
      $ForGeneratedCode.declareTable(this, _$ConsentRow._$table);

  Table<OutgoingEmailRow> get outgoingEmails =>
      $ForGeneratedCode.declareTable(this, _$OutgoingEmailRow._$table);

  Table<GlobalLockState> get globalLockStates =>
      $ForGeneratedCode.declareTable(this, _$GlobalLockState._$table);

  Table<ModerationCaseRow> get moderationCases =>
      $ForGeneratedCode.declareTable(this, _$ModerationCaseRow._$table);

  Table<ModerationActionLog> get moderationActionLogs =>
      $ForGeneratedCode.declareTable(this, _$ModerationActionLog._$table);

  Table<NeatTaskStatus> get neatTaskStatuses =>
      $ForGeneratedCode.declareTable(this, _$NeatTaskStatus._$table);

  Table<PackageRow> get packages =>
      $ForGeneratedCode.declareTable(this, _$PackageRow._$table);

  Table<PackageUploader> get packageUploaders =>
      $ForGeneratedCode.declareTable(this, _$PackageUploader._$table);

  Table<PackageVersionRow> get packageVersions =>
      $ForGeneratedCode.declareTable(this, _$PackageVersionRow._$table);

  Table<PackageVersionAssetRow> get packageVersionAssets =>
      $ForGeneratedCode.declareTable(this, _$PackageVersionAssetRow._$table);

  Table<PackageTombstone> get packageTombstones =>
      $ForGeneratedCode.declareTable(this, _$PackageTombstone._$table);

  Table<PackageDeletionRequest> get packageDeletionRequests =>
      $ForGeneratedCode.declareTable(this, _$PackageDeletionRequest._$table);

  Table<ReservedPackage> get reservedPackages =>
      $ForGeneratedCode.declareTable(this, _$ReservedPackage._$table);

  Table<DownloadCount> get downloadCounts =>
      $ForGeneratedCode.declareTable(this, _$DownloadCount._$table);

  Table<PublisherRow> get publishers =>
      $ForGeneratedCode.declareTable(this, _$PublisherRow._$table);

  Table<PublisherMemberRow> get publisherMembers =>
      $ForGeneratedCode.declareTable(this, _$PublisherMemberRow._$table);

  Table<SecurityAdvisoryRow> get securityAdvisories =>
      $ForGeneratedCode.declareTable(this, _$SecurityAdvisoryRow._$table);

  Table<SecurityAdvisoryPackage> get securityAdvisoryPackages =>
      $ForGeneratedCode.declareTable(this, _$SecurityAdvisoryPackage._$table);

  Table<Task> get tasks => $ForGeneratedCode.declareTable(this, _$Task._$table);

  Table<TaskDependency> get taskDependencies =>
      $ForGeneratedCode.declareTable(this, _$TaskDependency._$table);

  Table<TaskVersion> get taskVersions =>
      $ForGeneratedCode.declareTable(this, _$TaskVersion._$table);

  Table<TaskAbortedToken> get taskAbortedTokens =>
      $ForGeneratedCode.declareTable(this, _$TaskAbortedToken._$table);

  /// Create tables defined in [PrimarySchema].
  ///
  /// Calling this on an empty database will create the tables
  /// defined in [PrimarySchema]. In production it's often better to
  /// use [createPrimarySchemaTables] and manage migrations using
  /// external tools.
  ///
  /// This method is mostly useful for testing.
  ///
  /// > [!WARNING]
  /// > If the database is **not empty** behavior is undefined, most
  /// > likely this operation will fail.
  Future<void> createTables() async =>
      $ForGeneratedCode.createTables(context: this, tables: _$tables);
}

/// Get SQL [DDL statements][1] for tables defined in [PrimarySchema].
///
/// This returns a SQL script with multiple DDL statements separated by `;`
/// using the specified [dialect].
///
/// Executing these statements in an empty database will create the tables
/// defined in [PrimarySchema]. In practice, this method is often used for
/// printing the DDL statements, such that migrations can be managed by
/// external tools.
///
/// [1]: https://en.wikipedia.org/wiki/Data_definition_language
String createPrimarySchemaTables(SqlDialect dialect) => $ForGeneratedCode
    .createTableSchema(dialect: dialect, tables: PrimarySchemaSchema._$tables);

final class _$UserRow extends UserRow {
  _$UserRow._(
    this.userId,
    this.oauthUserId,
    this.email,
    this.createdAt,
    this.isDeleted,
    this.isModerated,
    this.moderatedAt,
    this.moderatedReason,
  );

  @override
  final String userId;

  @override
  final String? oauthUserId;

  @override
  final String? email;

  @override
  final DateTime? createdAt;

  @override
  final bool isDeleted;

  @override
  final bool isModerated;

  @override
  final DateTime? moderatedAt;

  @override
  final String? moderatedReason;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'users',
    columns: <String>[
      'user_id',
      'oauth_user_id',
      'email',
      'created_at',
      'is_deleted',
      'is_moderated',
      'moderated_at',
      'moderated_reason',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['user_id'],
    unique: <List<String>>[
      ['oauth_user_id'],
    ],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['oauth_user_id'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['email'],
      ),
    ],
    readRow: _$UserRow._$fromDatabase,
  );

  static UserRow? _$fromDatabase(RowReader row) {
    final userId = row.readString();
    final oauthUserId = row.readString();
    final email = row.readString();
    final createdAt = row.readDateTime();
    final isDeleted = row.readBool();
    final isModerated = row.readBool();
    final moderatedAt = row.readDateTime();
    final moderatedReason = row.readString();
    if (userId == null &&
        oauthUserId == null &&
        email == null &&
        createdAt == null &&
        isDeleted == null &&
        isModerated == null &&
        moderatedAt == null &&
        moderatedReason == null) {
      return null;
    }
    return _$UserRow._(
      userId!,
      oauthUserId,
      email,
      createdAt,
      isDeleted!,
      isModerated!,
      moderatedAt,
      moderatedReason,
    );
  }

  @override
  String toString() =>
      'UserRow(userId: "$userId", oauthUserId: "$oauthUserId", email: "$email", createdAt: "$createdAt", isDeleted: "$isDeleted", isModerated: "$isModerated", moderatedAt: "$moderatedAt", moderatedReason: "$moderatedReason")';
}

/// Extension methods for table defined in [UserRow].
extension TableUserRowExt on Table<UserRow> {
  /// Insert row into the `users` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<UserRow> insert({
    required Expr<String> userId,
    Expr<String?>? oauthUserId,
    Expr<String?>? email,
    Expr<DateTime?>? createdAt,
    required Expr<bool> isDeleted,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    Expr<String?>? moderatedReason,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      userId,
      oauthUserId,
      email,
      createdAt,
      isDeleted,
      isModerated,
      moderatedAt,
      moderatedReason,
    ],
  );

  /// Insert row into the `users` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `oauthUserId`, `email`, `createdAt`, `isDeleted`, `isModerated`, `moderatedAt`, `moderatedReason`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<UserRow> upsert({
    required Expr<String> userId,
    Expr<String?>? oauthUserId,
    Expr<String?>? email,
    Expr<DateTime?>? createdAt,
    required Expr<bool> isDeleted,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    Expr<String?>? moderatedReason,
  }) =>
      insert(
            userId: userId,
            oauthUserId: oauthUserId,
            email: email,
            createdAt: createdAt,
            isDeleted: isDeleted,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            moderatedReason: moderatedReason,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              oauthUserId: excluded.oauthUserId,
              email: excluded.email,
              createdAt: excluded.createdAt,
              isDeleted: excluded.isDeleted,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              moderatedReason: excluded.moderatedReason,
            ),
          );

  /// Insert row into the `users` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<UserRow> insertValue({
    required String userId,
    String? oauthUserId,
    String? email,
    DateTime? createdAt,
    required bool isDeleted,
    required bool isModerated,
    DateTime? moderatedAt,
    String? moderatedReason,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      userId.asExpr,
      oauthUserId.asExpr,
      email.asExpr,
      createdAt.asExpr,
      isDeleted.asExpr,
      isModerated.asExpr,
      moderatedAt.asExpr,
      moderatedReason.asExpr,
    ],
  );

  /// Insert row into the `users` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `oauthUserId`, `email`, `createdAt`, `isDeleted`, `isModerated`, `moderatedAt`, `moderatedReason`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<UserRow> upsertValue({
    required String userId,
    String? oauthUserId,
    String? email,
    DateTime? createdAt,
    required bool isDeleted,
    required bool isModerated,
    DateTime? moderatedAt,
    String? moderatedReason,
  }) =>
      insertValue(
            userId: userId,
            oauthUserId: oauthUserId,
            email: email,
            createdAt: createdAt,
            isDeleted: isDeleted,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            moderatedReason: moderatedReason,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              oauthUserId: excluded.oauthUserId,
              email: excluded.email,
              createdAt: excluded.createdAt,
              isDeleted: excluded.isDeleted,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              moderatedReason: excluded.moderatedReason,
            ),
          );

  /// Bulk insert rows into the `users` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<UserRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) userId,
    String? Function(T row)? oauthUserId,
    String? Function(T row)? email,
    DateTime? Function(T row)? createdAt,
    required bool Function(T row) isDeleted,
    required bool Function(T row) isModerated,
    DateTime? Function(T row)? moderatedAt,
    String? Function(T row)? moderatedReason,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      userId,
      oauthUserId,
      email,
      createdAt,
      isDeleted,
      isModerated,
      moderatedAt,
      moderatedReason,
    ],
  );

  /// Delete a single row from the `users` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<UserRow> delete(String userId) =>
      $ForGeneratedCode.deleteSingle(byKey(userId), _$UserRow._$table);
}

/// Extension methods for building queries against the `users` table.
extension QueryUserRowExt on Query<(Expr<UserRow>,)> {
  /// Lookup a single row in `users` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<UserRow>,)> byKey(String userId) =>
      where((userRow) => userRow.userId.equalsValue(userId)).first;

  /// Update all rows in the `users` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<UserRow> update(
    UpdateSet<UserRow> Function(
      Expr<UserRow> userRow,
      UpdateSet<UserRow> Function({
        Expr<String> userId,
        Expr<String?> oauthUserId,
        Expr<String?> email,
        Expr<DateTime?> createdAt,
        Expr<bool> isDeleted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<String?> moderatedReason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<UserRow>(
    this,
    _$UserRow._$table,
    (userRow) => updateBuilder(
      userRow,
      ({
        Expr<String>? userId,
        Expr<String?>? oauthUserId,
        Expr<String?>? email,
        Expr<DateTime?>? createdAt,
        Expr<bool>? isDeleted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<String?>? moderatedReason,
      }) => $ForGeneratedCode.buildUpdate<UserRow>([
        userId,
        oauthUserId,
        email,
        createdAt,
        isDeleted,
        isModerated,
        moderatedAt,
        moderatedReason,
      ]),
    ),
  );

  /// Lookup a single row in `users` table using the
  /// `oauthUserId` field
  ///
  /// We know that lookup by the `oauthUserId` field returns
  /// at-most one row because the [Unique] annotation in [UserRow].
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<UserRow>,)> byOauthUserId(String oauthUserId) =>
      where((userRow) => userRow.oauthUserId.equalsValue(oauthUserId)).first;

  /// Delete all rows in the `users` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<UserRow> delete() => $ForGeneratedCode.delete(this, _$UserRow._$table);
}

/// Extension methods for building point queries against the `users` table.
extension QuerySingleUserRowExt on QuerySingle<(Expr<UserRow>,)> {
  /// Update the row (if any) in the `users` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<UserRow> update(
    UpdateSet<UserRow> Function(
      Expr<UserRow> userRow,
      UpdateSet<UserRow> Function({
        Expr<String> userId,
        Expr<String?> oauthUserId,
        Expr<String?> email,
        Expr<DateTime?> createdAt,
        Expr<bool> isDeleted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<String?> moderatedReason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<UserRow>(
    this,
    _$UserRow._$table,
    (userRow) => updateBuilder(
      userRow,
      ({
        Expr<String>? userId,
        Expr<String?>? oauthUserId,
        Expr<String?>? email,
        Expr<DateTime?>? createdAt,
        Expr<bool>? isDeleted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<String?>? moderatedReason,
      }) => $ForGeneratedCode.buildUpdate<UserRow>([
        userId,
        oauthUserId,
        email,
        createdAt,
        isDeleted,
        isModerated,
        moderatedAt,
        moderatedReason,
      ]),
    ),
  );

  /// Delete the row (if any) in the `users` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<UserRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$UserRow._$table);
}

/// Extension methods for expressions on a row in the `users` table.
extension ExpressionUserRowExt on Expr<UserRow> {
  Expr<String> get userId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The Google OAuth2 ID of the user.
  ///
  /// This may be `null` for users that never logged in since we've started
  /// tracking authentications, or if the user [isDeleted] and the user row
  /// is retained for audit purposes.
  Expr<String?> get oauthUserId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get email =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  Expr<bool> get isDeleted =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.boolean);

  Expr<bool> get isModerated =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  Expr<String?> get moderatedReason =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// Get [SubQuery] of rows from the `userSessions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [UserSession] rows,
  /// where [UserSession.userId]
  /// references [UserRow.userId]
  /// in this row.
  SubQuery<(Expr<UserSession>,)> get sessions => $ForGeneratedCode
      .subqueryTable(_$UserSession._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `packageLikes` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageLike] rows,
  /// where [PackageLike.userId]
  /// references [UserRow.userId]
  /// in this row.
  SubQuery<(Expr<PackageLike>,)> get likedPackages => $ForGeneratedCode
      .subqueryTable(_$PackageLike._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `packageUploaders` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageUploader] rows,
  /// where [PackageUploader.userId]
  /// references [UserRow.userId]
  /// in this row.
  SubQuery<(Expr<PackageUploader>,)> get uploadedPackages => $ForGeneratedCode
      .subqueryTable(_$PackageUploader._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `publisherMembers` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PublisherMemberRow] rows,
  /// where [PublisherMemberRow.userId]
  /// references [UserRow.userId]
  /// in this row.
  SubQuery<(Expr<PublisherMemberRow>,)> get publisherMemberships =>
      $ForGeneratedCode
          .subqueryTable(_$PublisherMemberRow._$table)
          .where((r) => r.userId.equalsUnlessNull(userId));
}

extension ExpressionNullableUserRowExt on Expr<UserRow?> {
  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The Google OAuth2 ID of the user.
  ///
  /// This may be `null` for users that never logged in since we've started
  /// tracking authentications, or if the user [isDeleted] and the user row
  /// is retained for audit purposes.
  Expr<String?> get oauthUserId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get email =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  Expr<bool?> get isDeleted =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.boolean);

  Expr<bool?> get isModerated =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  Expr<String?> get moderatedReason =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// Get [SubQuery] of rows from the `userSessions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [UserSession] rows,
  /// where [UserSession.userId]
  /// references [UserRow.userId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<UserSession>,)> get sessions => $ForGeneratedCode
      .subqueryTable(_$UserSession._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `packageLikes` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageLike] rows,
  /// where [PackageLike.userId]
  /// references [UserRow.userId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageLike>,)> get likedPackages => $ForGeneratedCode
      .subqueryTable(_$PackageLike._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `packageUploaders` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageUploader] rows,
  /// where [PackageUploader.userId]
  /// references [UserRow.userId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageUploader>,)> get uploadedPackages => $ForGeneratedCode
      .subqueryTable(_$PackageUploader._$table)
      .where((r) => r.userId.equalsUnlessNull(userId));

  /// Get [SubQuery] of rows from the `publisherMembers` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PublisherMemberRow] rows,
  /// where [PublisherMemberRow.userId]
  /// references [UserRow.userId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PublisherMemberRow>,)> get publisherMemberships =>
      $ForGeneratedCode
          .subqueryTable(_$PublisherMemberRow._$table)
          .where((r) => r.userId.equalsUnlessNull(userId));

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => userId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinUserRowPackageLikeExt
    on InnerJoin<(Expr<UserRow>,), (Expr<PackageLike>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageLike.userId].
  Query<(Expr<UserRow>, Expr<PackageLike>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension LeftJoinUserRowPackageLikeExt
    on LeftJoin<(Expr<UserRow>,), (Expr<PackageLike>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageLike.userId].
  Query<(Expr<UserRow>, Expr<PackageLike?>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension RightJoinUserRowPackageLikeExt
    on RightJoin<(Expr<UserRow>,), (Expr<PackageLike>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageLike.userId].
  Query<(Expr<UserRow?>, Expr<PackageLike>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension InnerJoinUserRowPackageUploaderExt
    on InnerJoin<(Expr<UserRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageUploader.userId].
  Query<(Expr<UserRow>, Expr<PackageUploader>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension LeftJoinUserRowPackageUploaderExt
    on LeftJoin<(Expr<UserRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageUploader.userId].
  Query<(Expr<UserRow>, Expr<PackageUploader?>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension RightJoinUserRowPackageUploaderExt
    on RightJoin<(Expr<UserRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PackageUploader.userId].
  Query<(Expr<UserRow?>, Expr<PackageUploader>)> usingUserRow() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension InnerJoinUserRowPublisherMemberRowExt
    on InnerJoin<(Expr<UserRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PublisherMemberRow.userId].
  Query<(Expr<UserRow>, Expr<PublisherMemberRow>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension LeftJoinUserRowPublisherMemberRowExt
    on LeftJoin<(Expr<UserRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PublisherMemberRow.userId].
  Query<(Expr<UserRow>, Expr<PublisherMemberRow?>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension RightJoinUserRowPublisherMemberRowExt
    on RightJoin<(Expr<UserRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [PublisherMemberRow.userId].
  Query<(Expr<UserRow?>, Expr<PublisherMemberRow>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension InnerJoinUserRowUserSessionExt
    on InnerJoin<(Expr<UserRow>,), (Expr<UserSession>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [UserSession.userId].
  Query<(Expr<UserRow>, Expr<UserSession>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension LeftJoinUserRowUserSessionExt
    on LeftJoin<(Expr<UserRow>,), (Expr<UserSession>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [UserSession.userId].
  Query<(Expr<UserRow>, Expr<UserSession?>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

extension RightJoinUserRowUserSessionExt
    on RightJoin<(Expr<UserRow>,), (Expr<UserSession>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserRow.userId] = [UserSession.userId].
  Query<(Expr<UserRow?>, Expr<UserSession>)> usingUser() =>
      on((a, b) => a.userId.equalsUnlessNull(b.userId));
}

/// `Table<UserRow>` conflict targets for use with `.onConflict`.
enum UserRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `userId`.
  primaryKey(['user_id']),

  /// `oauthUserId` conflict.
  ///
  /// Due to violation of the `UNIQUE` constraint on
  /// `oauthUserId`.
  ///
  /// Thus, the conflicting row has matching values for these fields.
  oauthUserId(['oauth_user_id']);

  const UserRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertUserRowExt on Insert<UserRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((userRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<UserRow> onConflict(UserRowConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictUserRowExt on InsertOnConflict<UserRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `userRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<UserRow> update(
    UpdateSet<UserRow> Function(
      Expr<UserRow> userRow,
      Expr<UserRow> excluded,
      UpdateSet<UserRow> Function({
        Expr<String> userId,
        Expr<String?> oauthUserId,
        Expr<String?> email,
        Expr<DateTime?> createdAt,
        Expr<bool> isDeleted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<String?> moderatedReason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<UserRow>(
    this,
    (userRow, excluded) => updateBuilder(
      userRow,
      excluded,
      ({
        Expr<String>? userId,
        Expr<String?>? oauthUserId,
        Expr<String?>? email,
        Expr<DateTime?>? createdAt,
        Expr<bool>? isDeleted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<String?>? moderatedReason,
      }) => $ForGeneratedCode.buildUpdate<UserRow>([
        userId,
        oauthUserId,
        email,
        createdAt,
        isDeleted,
        isModerated,
        moderatedAt,
        moderatedReason,
      ]),
    ),
  );
}

extension InsertSingleUserRowExt on InsertSingle<UserRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((userRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<UserRow> onConflict(UserRowConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleUserRowExt on InsertOnConflictSingle<UserRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `userRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<UserRow> update(
    UpdateSet<UserRow> Function(
      Expr<UserRow> userRow,
      Expr<UserRow> excluded,
      UpdateSet<UserRow> Function({
        Expr<String> userId,
        Expr<String?> oauthUserId,
        Expr<String?> email,
        Expr<DateTime?> createdAt,
        Expr<bool> isDeleted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<String?> moderatedReason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<UserRow>(
    this,
    (userRow, excluded) => updateBuilder(
      userRow,
      excluded,
      ({
        Expr<String>? userId,
        Expr<String?>? oauthUserId,
        Expr<String?>? email,
        Expr<DateTime?>? createdAt,
        Expr<bool>? isDeleted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<String?>? moderatedReason,
      }) => $ForGeneratedCode.buildUpdate<UserRow>([
        userId,
        oauthUserId,
        email,
        createdAt,
        isDeleted,
        isModerated,
        moderatedAt,
        moderatedReason,
      ]),
    ),
  );
}

final class _$UserSession extends UserSession {
  _$UserSession._(
    this.sessionId,
    this.userId,
    this.email,
    this.name,
    this.imageUrl,
    this.created,
    this.expires,
    this.authenticatedAt,
    this.csrfToken,
    this.openidNonce,
    this.accessToken,
    this.grantedScopes,
  );

  @override
  final String sessionId;

  @override
  final String? userId;

  @override
  final String? email;

  @override
  final String? name;

  @override
  final String? imageUrl;

  @override
  final DateTime created;

  @override
  final DateTime expires;

  @override
  final DateTime? authenticatedAt;

  @override
  final String? csrfToken;

  @override
  final String? openidNonce;

  @override
  final String? accessToken;

  @override
  final String? grantedScopes;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'user_sessions',
    columns: <String>[
      'session_id',
      'user_id',
      'email',
      'name',
      'image_url',
      'created',
      'expires',
      'authenticated_at',
      'csrf_token',
      'openid_nonce',
      'access_token',
      'granted_scopes',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['session_id'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'user',
        columns: ['user_id'],
        referencedTable: 'users',
        referencedColumns: ['user_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['user_id'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['expires'],
      ),
    ],
    readRow: _$UserSession._$fromDatabase,
  );

  static UserSession? _$fromDatabase(RowReader row) {
    final sessionId = row.readString();
    final userId = row.readString();
    final email = row.readString();
    final name = row.readString();
    final imageUrl = row.readString();
    final created = row.readDateTime();
    final expires = row.readDateTime();
    final authenticatedAt = row.readDateTime();
    final csrfToken = row.readString();
    final openidNonce = row.readString();
    final accessToken = row.readString();
    final grantedScopes = row.readString();
    if (sessionId == null &&
        userId == null &&
        email == null &&
        name == null &&
        imageUrl == null &&
        created == null &&
        expires == null &&
        authenticatedAt == null &&
        csrfToken == null &&
        openidNonce == null &&
        accessToken == null &&
        grantedScopes == null) {
      return null;
    }
    return _$UserSession._(
      sessionId!,
      userId,
      email,
      name,
      imageUrl,
      created!,
      expires!,
      authenticatedAt,
      csrfToken,
      openidNonce,
      accessToken,
      grantedScopes,
    );
  }

  @override
  String toString() =>
      'UserSession(sessionId: "$sessionId", userId: "$userId", email: "$email", name: "$name", imageUrl: "$imageUrl", created: "$created", expires: "$expires", authenticatedAt: "$authenticatedAt", csrfToken: "$csrfToken", openidNonce: "$openidNonce", accessToken: "$accessToken", grantedScopes: "$grantedScopes")';
}

/// Extension methods for table defined in [UserSession].
extension TableUserSessionExt on Table<UserSession> {
  /// Insert row into the `userSessions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<UserSession> insert({
    required Expr<String> sessionId,
    Expr<String?>? userId,
    Expr<String?>? email,
    Expr<String?>? name,
    Expr<String?>? imageUrl,
    required Expr<DateTime> created,
    required Expr<DateTime> expires,
    Expr<DateTime?>? authenticatedAt,
    Expr<String?>? csrfToken,
    Expr<String?>? openidNonce,
    Expr<String?>? accessToken,
    Expr<String?>? grantedScopes,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      sessionId,
      userId,
      email,
      name,
      imageUrl,
      created,
      expires,
      authenticatedAt,
      csrfToken,
      openidNonce,
      accessToken,
      grantedScopes,
    ],
  );

  /// Insert row into the `userSessions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `userId`, `email`, `name`, `imageUrl`, `created`, `expires`, `authenticatedAt`, `csrfToken`, `openidNonce`, `accessToken`, `grantedScopes`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<UserSession> upsert({
    required Expr<String> sessionId,
    Expr<String?>? userId,
    Expr<String?>? email,
    Expr<String?>? name,
    Expr<String?>? imageUrl,
    required Expr<DateTime> created,
    required Expr<DateTime> expires,
    Expr<DateTime?>? authenticatedAt,
    Expr<String?>? csrfToken,
    Expr<String?>? openidNonce,
    Expr<String?>? accessToken,
    Expr<String?>? grantedScopes,
  }) =>
      insert(
            sessionId: sessionId,
            userId: userId,
            email: email,
            name: name,
            imageUrl: imageUrl,
            created: created,
            expires: expires,
            authenticatedAt: authenticatedAt,
            csrfToken: csrfToken,
            openidNonce: openidNonce,
            accessToken: accessToken,
            grantedScopes: grantedScopes,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              userId: excluded.userId,
              email: excluded.email,
              name: excluded.name,
              imageUrl: excluded.imageUrl,
              created: excluded.created,
              expires: excluded.expires,
              authenticatedAt: excluded.authenticatedAt,
              csrfToken: excluded.csrfToken,
              openidNonce: excluded.openidNonce,
              accessToken: excluded.accessToken,
              grantedScopes: excluded.grantedScopes,
            ),
          );

  /// Insert row into the `userSessions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<UserSession> insertValue({
    required String sessionId,
    String? userId,
    String? email,
    String? name,
    String? imageUrl,
    required DateTime created,
    required DateTime expires,
    DateTime? authenticatedAt,
    String? csrfToken,
    String? openidNonce,
    String? accessToken,
    String? grantedScopes,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      sessionId.asExpr,
      userId.asExpr,
      email.asExpr,
      name.asExpr,
      imageUrl.asExpr,
      created.asExpr,
      expires.asExpr,
      authenticatedAt.asExpr,
      csrfToken.asExpr,
      openidNonce.asExpr,
      accessToken.asExpr,
      grantedScopes.asExpr,
    ],
  );

  /// Insert row into the `userSessions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `userId`, `email`, `name`, `imageUrl`, `created`, `expires`, `authenticatedAt`, `csrfToken`, `openidNonce`, `accessToken`, `grantedScopes`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<UserSession> upsertValue({
    required String sessionId,
    String? userId,
    String? email,
    String? name,
    String? imageUrl,
    required DateTime created,
    required DateTime expires,
    DateTime? authenticatedAt,
    String? csrfToken,
    String? openidNonce,
    String? accessToken,
    String? grantedScopes,
  }) =>
      insertValue(
            sessionId: sessionId,
            userId: userId,
            email: email,
            name: name,
            imageUrl: imageUrl,
            created: created,
            expires: expires,
            authenticatedAt: authenticatedAt,
            csrfToken: csrfToken,
            openidNonce: openidNonce,
            accessToken: accessToken,
            grantedScopes: grantedScopes,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              userId: excluded.userId,
              email: excluded.email,
              name: excluded.name,
              imageUrl: excluded.imageUrl,
              created: excluded.created,
              expires: excluded.expires,
              authenticatedAt: excluded.authenticatedAt,
              csrfToken: excluded.csrfToken,
              openidNonce: excluded.openidNonce,
              accessToken: excluded.accessToken,
              grantedScopes: excluded.grantedScopes,
            ),
          );

  /// Bulk insert rows into the `userSessions` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<UserSession> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) sessionId,
    String? Function(T row)? userId,
    String? Function(T row)? email,
    String? Function(T row)? name,
    String? Function(T row)? imageUrl,
    required DateTime Function(T row) created,
    required DateTime Function(T row) expires,
    DateTime? Function(T row)? authenticatedAt,
    String? Function(T row)? csrfToken,
    String? Function(T row)? openidNonce,
    String? Function(T row)? accessToken,
    String? Function(T row)? grantedScopes,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      sessionId,
      userId,
      email,
      name,
      imageUrl,
      created,
      expires,
      authenticatedAt,
      csrfToken,
      openidNonce,
      accessToken,
      grantedScopes,
    ],
  );

  /// Delete a single row from the `userSessions` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<UserSession> delete(String sessionId) =>
      $ForGeneratedCode.deleteSingle(byKey(sessionId), _$UserSession._$table);
}

/// Extension methods for building queries against the `userSessions` table.
extension QueryUserSessionExt on Query<(Expr<UserSession>,)> {
  /// Lookup a single row in `userSessions` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<UserSession>,)> byKey(String sessionId) => where(
    (userSession) => userSession.sessionId.equalsValue(sessionId),
  ).first;

  /// Update all rows in the `userSessions` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<UserSession> update(
    UpdateSet<UserSession> Function(
      Expr<UserSession> userSession,
      UpdateSet<UserSession> Function({
        Expr<String> sessionId,
        Expr<String?> userId,
        Expr<String?> email,
        Expr<String?> name,
        Expr<String?> imageUrl,
        Expr<DateTime> created,
        Expr<DateTime> expires,
        Expr<DateTime?> authenticatedAt,
        Expr<String?> csrfToken,
        Expr<String?> openidNonce,
        Expr<String?> accessToken,
        Expr<String?> grantedScopes,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<UserSession>(
    this,
    _$UserSession._$table,
    (userSession) => updateBuilder(
      userSession,
      ({
        Expr<String>? sessionId,
        Expr<String?>? userId,
        Expr<String?>? email,
        Expr<String?>? name,
        Expr<String?>? imageUrl,
        Expr<DateTime>? created,
        Expr<DateTime>? expires,
        Expr<DateTime?>? authenticatedAt,
        Expr<String?>? csrfToken,
        Expr<String?>? openidNonce,
        Expr<String?>? accessToken,
        Expr<String?>? grantedScopes,
      }) => $ForGeneratedCode.buildUpdate<UserSession>([
        sessionId,
        userId,
        email,
        name,
        imageUrl,
        created,
        expires,
        authenticatedAt,
        csrfToken,
        openidNonce,
        accessToken,
        grantedScopes,
      ]),
    ),
  );

  /// Delete all rows in the `userSessions` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<UserSession> delete() =>
      $ForGeneratedCode.delete(this, _$UserSession._$table);
}

/// Extension methods for building point queries against the `userSessions` table.
extension QuerySingleUserSessionExt on QuerySingle<(Expr<UserSession>,)> {
  /// Update the row (if any) in the `userSessions` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<UserSession> update(
    UpdateSet<UserSession> Function(
      Expr<UserSession> userSession,
      UpdateSet<UserSession> Function({
        Expr<String> sessionId,
        Expr<String?> userId,
        Expr<String?> email,
        Expr<String?> name,
        Expr<String?> imageUrl,
        Expr<DateTime> created,
        Expr<DateTime> expires,
        Expr<DateTime?> authenticatedAt,
        Expr<String?> csrfToken,
        Expr<String?> openidNonce,
        Expr<String?> accessToken,
        Expr<String?> grantedScopes,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<UserSession>(
    this,
    _$UserSession._$table,
    (userSession) => updateBuilder(
      userSession,
      ({
        Expr<String>? sessionId,
        Expr<String?>? userId,
        Expr<String?>? email,
        Expr<String?>? name,
        Expr<String?>? imageUrl,
        Expr<DateTime>? created,
        Expr<DateTime>? expires,
        Expr<DateTime?>? authenticatedAt,
        Expr<String?>? csrfToken,
        Expr<String?>? openidNonce,
        Expr<String?>? accessToken,
        Expr<String?>? grantedScopes,
      }) => $ForGeneratedCode.buildUpdate<UserSession>([
        sessionId,
        userId,
        email,
        name,
        imageUrl,
        created,
        expires,
        authenticatedAt,
        csrfToken,
        openidNonce,
        accessToken,
        grantedScopes,
      ]),
    ),
  );

  /// Delete the row (if any) in the `userSessions` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<UserSession> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$UserSession._$table);
}

/// Extension methods for expressions on a row in the `userSessions` table.
extension ExpressionUserSessionExt on Expr<UserSession> {
  /// The session ID, a random UUID String.
  Expr<String> get sessionId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The id of the `User` that has this session.
  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The email of the `User` that has this session.
  Expr<String?> get email =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The name of the `User` - given by the authentication provider.
  Expr<String?> get name =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The profile image URL of the `User` - given by the authentication provider.
  Expr<String?> get imageUrl =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// The time when the session was created.
  Expr<DateTime> get created =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The time when the session will expire.
  Expr<DateTime> get expires =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  /// The time when the session was last authenticated.
  Expr<DateTime?> get authenticatedAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// The CSRF token that the session uses.
  Expr<String?> get csrfToken =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  /// The random value used for OpenID authentication.
  Expr<String?> get openidNonce =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  /// The access token from the OpenID authentication.
  Expr<String?> get accessToken =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// The granted scopes from the OpenID authentication.
  Expr<String?> get grantedScopes =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId], if any.
  Expr<UserRow?> get user => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first;
}

extension ExpressionNullableUserSessionExt on Expr<UserSession?> {
  /// The session ID, a random UUID String.
  Expr<String?> get sessionId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The id of the `User` that has this session.
  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The email of the `User` that has this session.
  Expr<String?> get email =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The name of the `User` - given by the authentication provider.
  Expr<String?> get name =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The profile image URL of the `User` - given by the authentication provider.
  Expr<String?> get imageUrl =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// The time when the session was created.
  Expr<DateTime?> get created =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The time when the session will expire.
  Expr<DateTime?> get expires =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  /// The time when the session was last authenticated.
  Expr<DateTime?> get authenticatedAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// The CSRF token that the session uses.
  Expr<String?> get csrfToken =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  /// The random value used for OpenID authentication.
  Expr<String?> get openidNonce =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  /// The access token from the OpenID authentication.
  Expr<String?> get accessToken =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// The granted scopes from the OpenID authentication.
  Expr<String?> get grantedScopes =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<UserRow?> get user => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => sessionId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinUserSessionUserRowExt
    on InnerJoin<(Expr<UserSession>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserSession.userId] = [UserRow.userId].
  Query<(Expr<UserSession>, Expr<UserRow>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension LeftJoinUserSessionUserRowExt
    on LeftJoin<(Expr<UserSession>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserSession.userId] = [UserRow.userId].
  Query<(Expr<UserSession>, Expr<UserRow?>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension RightJoinUserSessionUserRowExt
    on RightJoin<(Expr<UserSession>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [UserSession.userId] = [UserRow.userId].
  Query<(Expr<UserSession?>, Expr<UserRow>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

/// `Table<UserSession>` conflict targets for use with `.onConflict`.
enum UserSessionConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `sessionId`.
  primaryKey(['session_id']);

  const UserSessionConflict(this._fields);

  final List<String> _fields;
}

extension InsertUserSessionExt on Insert<UserSession> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((userSession, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<UserSession> onConflict(UserSessionConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictUserSessionExt on InsertOnConflict<UserSession> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `userSession` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<UserSession> update(
    UpdateSet<UserSession> Function(
      Expr<UserSession> userSession,
      Expr<UserSession> excluded,
      UpdateSet<UserSession> Function({
        Expr<String> sessionId,
        Expr<String?> userId,
        Expr<String?> email,
        Expr<String?> name,
        Expr<String?> imageUrl,
        Expr<DateTime> created,
        Expr<DateTime> expires,
        Expr<DateTime?> authenticatedAt,
        Expr<String?> csrfToken,
        Expr<String?> openidNonce,
        Expr<String?> accessToken,
        Expr<String?> grantedScopes,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<UserSession>(
    this,
    (userSession, excluded) => updateBuilder(
      userSession,
      excluded,
      ({
        Expr<String>? sessionId,
        Expr<String?>? userId,
        Expr<String?>? email,
        Expr<String?>? name,
        Expr<String?>? imageUrl,
        Expr<DateTime>? created,
        Expr<DateTime>? expires,
        Expr<DateTime?>? authenticatedAt,
        Expr<String?>? csrfToken,
        Expr<String?>? openidNonce,
        Expr<String?>? accessToken,
        Expr<String?>? grantedScopes,
      }) => $ForGeneratedCode.buildUpdate<UserSession>([
        sessionId,
        userId,
        email,
        name,
        imageUrl,
        created,
        expires,
        authenticatedAt,
        csrfToken,
        openidNonce,
        accessToken,
        grantedScopes,
      ]),
    ),
  );
}

extension InsertSingleUserSessionExt on InsertSingle<UserSession> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((userSession, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<UserSession> onConflict(UserSessionConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleUserSessionExt
    on InsertOnConflictSingle<UserSession> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `userSession` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<UserSession> update(
    UpdateSet<UserSession> Function(
      Expr<UserSession> userSession,
      Expr<UserSession> excluded,
      UpdateSet<UserSession> Function({
        Expr<String> sessionId,
        Expr<String?> userId,
        Expr<String?> email,
        Expr<String?> name,
        Expr<String?> imageUrl,
        Expr<DateTime> created,
        Expr<DateTime> expires,
        Expr<DateTime?> authenticatedAt,
        Expr<String?> csrfToken,
        Expr<String?> openidNonce,
        Expr<String?> accessToken,
        Expr<String?> grantedScopes,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<UserSession>(
    this,
    (userSession, excluded) => updateBuilder(
      userSession,
      excluded,
      ({
        Expr<String>? sessionId,
        Expr<String?>? userId,
        Expr<String?>? email,
        Expr<String?>? name,
        Expr<String?>? imageUrl,
        Expr<DateTime>? created,
        Expr<DateTime>? expires,
        Expr<DateTime?>? authenticatedAt,
        Expr<String?>? csrfToken,
        Expr<String?>? openidNonce,
        Expr<String?>? accessToken,
        Expr<String?>? grantedScopes,
      }) => $ForGeneratedCode.buildUpdate<UserSession>([
        sessionId,
        userId,
        email,
        name,
        imageUrl,
        created,
        expires,
        authenticatedAt,
        csrfToken,
        openidNonce,
        accessToken,
        grantedScopes,
      ]),
    ),
  );
}

final class _$PackageLike extends PackageLike {
  _$PackageLike._(this.userId, this.package, this.createdAt);

  @override
  final String userId;

  @override
  final String package;

  @override
  final DateTime createdAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_likes',
    columns: <String>['user_id', 'package', 'created_at'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['user_id', 'package'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'packageRow',
        columns: ['package'],
        referencedTable: 'packages',
        referencedColumns: ['name'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'userRow',
        columns: ['user_id'],
        referencedTable: 'users',
        referencedColumns: ['user_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: 'packageUser',
        sqlName: 'package_user',
        columns: ['package', 'user_id'],
      ),
    ],
    readRow: _$PackageLike._$fromDatabase,
  );

  static PackageLike? _$fromDatabase(RowReader row) {
    final userId = row.readString();
    final package = row.readString();
    final createdAt = row.readDateTime();
    if (userId == null && package == null && createdAt == null) {
      return null;
    }
    return _$PackageLike._(userId!, package!, createdAt!);
  }

  @override
  String toString() =>
      'PackageLike(userId: "$userId", package: "$package", createdAt: "$createdAt")';
}

/// Extension methods for table defined in [PackageLike].
extension TablePackageLikeExt on Table<PackageLike> {
  /// Insert row into the `packageLikes` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageLike> insert({
    required Expr<String> userId,
    required Expr<String> package,
    required Expr<DateTime> createdAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [userId, package, createdAt],
  );

  /// Insert row into the `packageLikes` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageLike> upsert({
    required Expr<String> userId,
    required Expr<String> package,
    required Expr<DateTime> createdAt,
  }) => insert(userId: userId, package: package, createdAt: createdAt)
      .onConflict(.primaryKey)
      .update((_, excluded, set) => set(createdAt: excluded.createdAt));

  /// Insert row into the `packageLikes` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageLike> insertValue({
    required String userId,
    required String package,
    required DateTime createdAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [userId.asExpr, package.asExpr, createdAt.asExpr],
  );

  /// Insert row into the `packageLikes` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageLike> upsertValue({
    required String userId,
    required String package,
    required DateTime createdAt,
  }) => insertValue(userId: userId, package: package, createdAt: createdAt)
      .onConflict(.primaryKey)
      .update((_, excluded, set) => set(createdAt: excluded.createdAt));

  /// Bulk insert rows into the `packageLikes` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageLike> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) userId,
    required String Function(T row) package,
    required DateTime Function(T row) createdAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [userId, package, createdAt],
  );

  /// Delete a single row from the `packageLikes` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageLike> delete(String userId, String package) =>
      $ForGeneratedCode.deleteSingle(
        byKey(userId, package),
        _$PackageLike._$table,
      );
}

/// Extension methods for building queries against the `packageLikes` table.
extension QueryPackageLikeExt on Query<(Expr<PackageLike>,)> {
  /// Lookup a single row in `packageLikes` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageLike>,)> byKey(String userId, String package) =>
      where(
        (packageLike) =>
            packageLike.userId.equalsValue(userId) &
            packageLike.package.equalsValue(package),
      ).first;

  /// Update all rows in the `packageLikes` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageLike> update(
    UpdateSet<PackageLike> Function(
      Expr<PackageLike> packageLike,
      UpdateSet<PackageLike> Function({
        Expr<String> userId,
        Expr<String> package,
        Expr<DateTime> createdAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageLike>(
    this,
    _$PackageLike._$table,
    (packageLike) => updateBuilder(
      packageLike,
      ({
        Expr<String>? userId,
        Expr<String>? package,
        Expr<DateTime>? createdAt,
      }) => $ForGeneratedCode.buildUpdate<PackageLike>([
        userId,
        package,
        createdAt,
      ]),
    ),
  );

  /// Delete all rows in the `packageLikes` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageLike> delete() =>
      $ForGeneratedCode.delete(this, _$PackageLike._$table);
}

/// Extension methods for building point queries against the `packageLikes` table.
extension QuerySinglePackageLikeExt on QuerySingle<(Expr<PackageLike>,)> {
  /// Update the row (if any) in the `packageLikes` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageLike> update(
    UpdateSet<PackageLike> Function(
      Expr<PackageLike> packageLike,
      UpdateSet<PackageLike> Function({
        Expr<String> userId,
        Expr<String> package,
        Expr<DateTime> createdAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageLike>(
    this,
    _$PackageLike._$table,
    (packageLike) => updateBuilder(
      packageLike,
      ({
        Expr<String>? userId,
        Expr<String>? package,
        Expr<DateTime>? createdAt,
      }) => $ForGeneratedCode.buildUpdate<PackageLike>([
        userId,
        package,
        createdAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packageLikes` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageLike> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageLike._$table);
}

/// Extension methods for expressions on a row in the `packageLikes` table.
extension ExpressionPackageLikeExt on Expr<PackageLike> {
  Expr<String> get userId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package].
  Expr<PackageRow> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first
      .asNotNull();

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId].
  Expr<UserRow> get userRow => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first
      .asNotNull();
}

extension ExpressionNullablePackageLikeExt on Expr<PackageLike?> {
  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PackageRow?> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first;

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<UserRow?> get userRow => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => userId.isNotNull() & package.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPackageLikePackageRowExt
    on InnerJoin<(Expr<PackageLike>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.package] = [PackageRow.name].
  Query<(Expr<PackageLike>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension LeftJoinPackageLikePackageRowExt
    on LeftJoin<(Expr<PackageLike>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.package] = [PackageRow.name].
  Query<(Expr<PackageLike>, Expr<PackageRow?>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension RightJoinPackageLikePackageRowExt
    on RightJoin<(Expr<PackageLike>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.package] = [PackageRow.name].
  Query<(Expr<PackageLike?>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension InnerJoinPackageLikeUserRowExt
    on InnerJoin<(Expr<PackageLike>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.userId] = [UserRow.userId].
  Query<(Expr<PackageLike>, Expr<UserRow>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension LeftJoinPackageLikeUserRowExt
    on LeftJoin<(Expr<PackageLike>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.userId] = [UserRow.userId].
  Query<(Expr<PackageLike>, Expr<UserRow?>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension RightJoinPackageLikeUserRowExt
    on RightJoin<(Expr<PackageLike>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageLike.userId] = [UserRow.userId].
  Query<(Expr<PackageLike?>, Expr<UserRow>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

/// `Table<PackageLike>` conflict targets for use with `.onConflict`.
enum PackageLikeConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `userId`, `package`.
  primaryKey(['user_id', 'package']);

  const PackageLikeConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageLikeExt on Insert<PackageLike> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageLike, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageLike> onConflict(PackageLikeConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageLikeExt on InsertOnConflict<PackageLike> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageLike` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageLike> update(
    UpdateSet<PackageLike> Function(
      Expr<PackageLike> packageLike,
      Expr<PackageLike> excluded,
      UpdateSet<PackageLike> Function({
        Expr<String> userId,
        Expr<String> package,
        Expr<DateTime> createdAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageLike>(
    this,
    (packageLike, excluded) => updateBuilder(
      packageLike,
      excluded,
      ({
        Expr<String>? userId,
        Expr<String>? package,
        Expr<DateTime>? createdAt,
      }) => $ForGeneratedCode.buildUpdate<PackageLike>([
        userId,
        package,
        createdAt,
      ]),
    ),
  );
}

extension InsertSinglePackageLikeExt on InsertSingle<PackageLike> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageLike, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageLike> onConflict(PackageLikeConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageLikeExt
    on InsertOnConflictSingle<PackageLike> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageLike` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageLike> update(
    UpdateSet<PackageLike> Function(
      Expr<PackageLike> packageLike,
      Expr<PackageLike> excluded,
      UpdateSet<PackageLike> Function({
        Expr<String> userId,
        Expr<String> package,
        Expr<DateTime> createdAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageLike>(
    this,
    (packageLike, excluded) => updateBuilder(
      packageLike,
      excluded,
      ({
        Expr<String>? userId,
        Expr<String>? package,
        Expr<DateTime>? createdAt,
      }) => $ForGeneratedCode.buildUpdate<PackageLike>([
        userId,
        package,
        createdAt,
      ]),
    ),
  );
}

final class _$AuditLogRecordRow extends AuditLogRecordRow {
  _$AuditLogRecordRow._(
    this.id,
    this.createdAt,
    this.expiresAt,
    this.kind,
    this.agent,
    this.summary,
    this.dataJson,
  );

  @override
  final String id;

  @override
  final DateTime createdAt;

  @override
  final DateTime expiresAt;

  @override
  final String kind;

  @override
  final String agent;

  @override
  final String summary;

  @override
  final JsonValue? dataJson;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'audit_log_records',
    columns: <String>[
      'id',
      'created_at',
      'expires_at',
      'kind',
      'agent',
      'summary',
      'data_json',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['created_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['expires_at'],
      ),
    ],
    readRow: _$AuditLogRecordRow._$fromDatabase,
  );

  static AuditLogRecordRow? _$fromDatabase(RowReader row) {
    final id = row.readString();
    final createdAt = row.readDateTime();
    final expiresAt = row.readDateTime();
    final kind = row.readString();
    final agent = row.readString();
    final summary = row.readString();
    final dataJson = row.readJsonValue();
    if (id == null &&
        createdAt == null &&
        expiresAt == null &&
        kind == null &&
        agent == null &&
        summary == null &&
        dataJson == null) {
      return null;
    }
    return _$AuditLogRecordRow._(
      id!,
      createdAt!,
      expiresAt!,
      kind!,
      agent!,
      summary!,
      dataJson,
    );
  }

  @override
  String toString() =>
      'AuditLogRecordRow(id: "$id", createdAt: "$createdAt", expiresAt: "$expiresAt", kind: "$kind", agent: "$agent", summary: "$summary", dataJson: "$dataJson")';
}

/// Extension methods for table defined in [AuditLogRecordRow].
extension TableAuditLogRecordRowExt on Table<AuditLogRecordRow> {
  /// Insert row into the `auditLogRecords` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<AuditLogRecordRow> insert({
    required Expr<String> id,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> expiresAt,
    required Expr<String> kind,
    required Expr<String> agent,
    required Expr<String> summary,
    Expr<JsonValue?>? dataJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [id, createdAt, expiresAt, kind, agent, summary, dataJson],
  );

  /// Insert row into the `auditLogRecords` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `expiresAt`, `kind`, `agent`, `summary`, `dataJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<AuditLogRecordRow> upsert({
    required Expr<String> id,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> expiresAt,
    required Expr<String> kind,
    required Expr<String> agent,
    required Expr<String> summary,
    Expr<JsonValue?>? dataJson,
  }) =>
      insert(
            id: id,
            createdAt: createdAt,
            expiresAt: expiresAt,
            kind: kind,
            agent: agent,
            summary: summary,
            dataJson: dataJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              expiresAt: excluded.expiresAt,
              kind: excluded.kind,
              agent: excluded.agent,
              summary: excluded.summary,
              dataJson: excluded.dataJson,
            ),
          );

  /// Insert row into the `auditLogRecords` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<AuditLogRecordRow> insertValue({
    required String id,
    required DateTime createdAt,
    required DateTime expiresAt,
    required String kind,
    required String agent,
    required String summary,
    JsonValue? dataJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id.asExpr,
      createdAt.asExpr,
      expiresAt.asExpr,
      kind.asExpr,
      agent.asExpr,
      summary.asExpr,
      dataJson.asExpr,
    ],
  );

  /// Insert row into the `auditLogRecords` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `expiresAt`, `kind`, `agent`, `summary`, `dataJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<AuditLogRecordRow> upsertValue({
    required String id,
    required DateTime createdAt,
    required DateTime expiresAt,
    required String kind,
    required String agent,
    required String summary,
    JsonValue? dataJson,
  }) =>
      insertValue(
            id: id,
            createdAt: createdAt,
            expiresAt: expiresAt,
            kind: kind,
            agent: agent,
            summary: summary,
            dataJson: dataJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              expiresAt: excluded.expiresAt,
              kind: excluded.kind,
              agent: excluded.agent,
              summary: excluded.summary,
              dataJson: excluded.dataJson,
            ),
          );

  /// Bulk insert rows into the `auditLogRecords` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<AuditLogRecordRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) id,
    required DateTime Function(T row) createdAt,
    required DateTime Function(T row) expiresAt,
    required String Function(T row) kind,
    required String Function(T row) agent,
    required String Function(T row) summary,
    JsonValue? Function(T row)? dataJson,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [id, createdAt, expiresAt, kind, agent, summary, dataJson],
  );

  /// Delete a single row from the `auditLogRecords` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<AuditLogRecordRow> delete(String id) =>
      $ForGeneratedCode.deleteSingle(byKey(id), _$AuditLogRecordRow._$table);
}

/// Extension methods for building queries against the `auditLogRecords` table.
extension QueryAuditLogRecordRowExt on Query<(Expr<AuditLogRecordRow>,)> {
  /// Lookup a single row in `auditLogRecords` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<AuditLogRecordRow>,)> byKey(String id) =>
      where((auditLogRecordRow) => auditLogRecordRow.id.equalsValue(id)).first;

  /// Update all rows in the `auditLogRecords` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<AuditLogRecordRow> update(
    UpdateSet<AuditLogRecordRow> Function(
      Expr<AuditLogRecordRow> auditLogRecordRow,
      UpdateSet<AuditLogRecordRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<String> kind,
        Expr<String> agent,
        Expr<String> summary,
        Expr<JsonValue?> dataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<AuditLogRecordRow>(
    this,
    _$AuditLogRecordRow._$table,
    (auditLogRecordRow) => updateBuilder(
      auditLogRecordRow,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<String>? kind,
        Expr<String>? agent,
        Expr<String>? summary,
        Expr<JsonValue?>? dataJson,
      }) => $ForGeneratedCode.buildUpdate<AuditLogRecordRow>([
        id,
        createdAt,
        expiresAt,
        kind,
        agent,
        summary,
        dataJson,
      ]),
    ),
  );

  /// Delete all rows in the `auditLogRecords` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<AuditLogRecordRow> delete() =>
      $ForGeneratedCode.delete(this, _$AuditLogRecordRow._$table);
}

/// Extension methods for building point queries against the `auditLogRecords` table.
extension QuerySingleAuditLogRecordRowExt
    on QuerySingle<(Expr<AuditLogRecordRow>,)> {
  /// Update the row (if any) in the `auditLogRecords` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<AuditLogRecordRow> update(
    UpdateSet<AuditLogRecordRow> Function(
      Expr<AuditLogRecordRow> auditLogRecordRow,
      UpdateSet<AuditLogRecordRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<String> kind,
        Expr<String> agent,
        Expr<String> summary,
        Expr<JsonValue?> dataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<AuditLogRecordRow>(
    this,
    _$AuditLogRecordRow._$table,
    (auditLogRecordRow) => updateBuilder(
      auditLogRecordRow,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<String>? kind,
        Expr<String>? agent,
        Expr<String>? summary,
        Expr<JsonValue?>? dataJson,
      }) => $ForGeneratedCode.buildUpdate<AuditLogRecordRow>([
        id,
        createdAt,
        expiresAt,
        kind,
        agent,
        summary,
        dataJson,
      ]),
    ),
  );

  /// Delete the row (if any) in the `auditLogRecords` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<AuditLogRecordRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$AuditLogRecordRow._$table);
}

/// Extension methods for expressions on a row in the `auditLogRecords` table.
extension ExpressionAuditLogRecordRowExt on Expr<AuditLogRecordRow> {
  /// Matches `AuditLogRecord.id`.
  Expr<String> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  Expr<DateTime> get expiresAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  Expr<String> get kind =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  Expr<String> get agent =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String> get summary =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Free-form data, mirrors `AuditLogRecord.data` as a JSONB column.
  Expr<JsonValue?> get dataJson =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.jsonValue);

  /// Get [SubQuery] of rows from the `auditLogAssociations` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [AuditLogAssociation] rows,
  /// where [AuditLogAssociation.recordId]
  /// references [AuditLogRecordRow.id]
  /// in this row.
  SubQuery<(Expr<AuditLogAssociation>,)> get associations => $ForGeneratedCode
      .subqueryTable(_$AuditLogAssociation._$table)
      .where((r) => r.recordId.equalsUnlessNull(id));
}

extension ExpressionNullableAuditLogRecordRowExt on Expr<AuditLogRecordRow?> {
  /// Matches `AuditLogRecord.id`.
  Expr<String?> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get expiresAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  Expr<String?> get kind =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  Expr<String?> get agent =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String?> get summary =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Free-form data, mirrors `AuditLogRecord.data` as a JSONB column.
  Expr<JsonValue?> get dataJson =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.jsonValue);

  /// Get [SubQuery] of rows from the `auditLogAssociations` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [AuditLogAssociation] rows,
  /// where [AuditLogAssociation.recordId]
  /// references [AuditLogRecordRow.id]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<AuditLogAssociation>,)> get associations => $ForGeneratedCode
      .subqueryTable(_$AuditLogAssociation._$table)
      .where((r) => r.recordId.equalsUnlessNull(id));

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => id.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinAuditLogRecordRowAuditLogAssociationExt
    on InnerJoin<(Expr<AuditLogRecordRow>,), (Expr<AuditLogAssociation>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogRecordRow.id] = [AuditLogAssociation.recordId].
  Query<(Expr<AuditLogRecordRow>, Expr<AuditLogAssociation>)> usingRecord() =>
      on((a, b) => a.id.equalsUnlessNull(b.recordId));
}

extension LeftJoinAuditLogRecordRowAuditLogAssociationExt
    on LeftJoin<(Expr<AuditLogRecordRow>,), (Expr<AuditLogAssociation>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogRecordRow.id] = [AuditLogAssociation.recordId].
  Query<(Expr<AuditLogRecordRow>, Expr<AuditLogAssociation?>)> usingRecord() =>
      on((a, b) => a.id.equalsUnlessNull(b.recordId));
}

extension RightJoinAuditLogRecordRowAuditLogAssociationExt
    on RightJoin<(Expr<AuditLogRecordRow>,), (Expr<AuditLogAssociation>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogRecordRow.id] = [AuditLogAssociation.recordId].
  Query<(Expr<AuditLogRecordRow?>, Expr<AuditLogAssociation>)> usingRecord() =>
      on((a, b) => a.id.equalsUnlessNull(b.recordId));
}

/// `Table<AuditLogRecordRow>` conflict targets for use with `.onConflict`.
enum AuditLogRecordRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `id`.
  primaryKey(['id']);

  const AuditLogRecordRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertAuditLogRecordRowExt on Insert<AuditLogRecordRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((auditLogRecordRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<AuditLogRecordRow> onConflict(
    AuditLogRecordRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictAuditLogRecordRowExt
    on InsertOnConflict<AuditLogRecordRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `auditLogRecordRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<AuditLogRecordRow> update(
    UpdateSet<AuditLogRecordRow> Function(
      Expr<AuditLogRecordRow> auditLogRecordRow,
      Expr<AuditLogRecordRow> excluded,
      UpdateSet<AuditLogRecordRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<String> kind,
        Expr<String> agent,
        Expr<String> summary,
        Expr<JsonValue?> dataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<AuditLogRecordRow>(
    this,
    (auditLogRecordRow, excluded) => updateBuilder(
      auditLogRecordRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<String>? kind,
        Expr<String>? agent,
        Expr<String>? summary,
        Expr<JsonValue?>? dataJson,
      }) => $ForGeneratedCode.buildUpdate<AuditLogRecordRow>([
        id,
        createdAt,
        expiresAt,
        kind,
        agent,
        summary,
        dataJson,
      ]),
    ),
  );
}

extension InsertSingleAuditLogRecordRowExt on InsertSingle<AuditLogRecordRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((auditLogRecordRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<AuditLogRecordRow> onConflict(
    AuditLogRecordRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleAuditLogRecordRowExt
    on InsertOnConflictSingle<AuditLogRecordRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `auditLogRecordRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<AuditLogRecordRow> update(
    UpdateSet<AuditLogRecordRow> Function(
      Expr<AuditLogRecordRow> auditLogRecordRow,
      Expr<AuditLogRecordRow> excluded,
      UpdateSet<AuditLogRecordRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<String> kind,
        Expr<String> agent,
        Expr<String> summary,
        Expr<JsonValue?> dataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<AuditLogRecordRow>(
    this,
    (auditLogRecordRow, excluded) => updateBuilder(
      auditLogRecordRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<String>? kind,
        Expr<String>? agent,
        Expr<String>? summary,
        Expr<JsonValue?>? dataJson,
      }) => $ForGeneratedCode.buildUpdate<AuditLogRecordRow>([
        id,
        createdAt,
        expiresAt,
        kind,
        agent,
        summary,
        dataJson,
      ]),
    ),
  );
}

final class _$AuditLogAssociation extends AuditLogAssociation {
  _$AuditLogAssociation._(
    this.recordId,
    this.recordCreatedAt,
    this.kind,
    this.value,
  );

  @override
  final String recordId;

  @override
  final DateTime recordCreatedAt;

  @override
  final String kind;

  @override
  final String value;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'audit_log_associations',
    columns: <String>['record_id', 'record_created_at', 'kind', 'value'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['record_id', 'kind', 'value'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'record',
        columns: ['record_id'],
        referencedTable: 'audit_log_records',
        referencedColumns: ['id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['record_created_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: 'kindValueCreated',
        sqlName: 'kind_value_created',
        columns: ['kind', 'value', 'record_created_at'],
      ),
    ],
    readRow: _$AuditLogAssociation._$fromDatabase,
  );

  static AuditLogAssociation? _$fromDatabase(RowReader row) {
    final recordId = row.readString();
    final recordCreatedAt = row.readDateTime();
    final kind = row.readString();
    final value = row.readString();
    if (recordId == null &&
        recordCreatedAt == null &&
        kind == null &&
        value == null) {
      return null;
    }
    return _$AuditLogAssociation._(recordId!, recordCreatedAt!, kind!, value!);
  }

  @override
  String toString() =>
      'AuditLogAssociation(recordId: "$recordId", recordCreatedAt: "$recordCreatedAt", kind: "$kind", value: "$value")';
}

/// Extension methods for table defined in [AuditLogAssociation].
extension TableAuditLogAssociationExt on Table<AuditLogAssociation> {
  /// Insert row into the `auditLogAssociations` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<AuditLogAssociation> insert({
    required Expr<String> recordId,
    required Expr<DateTime> recordCreatedAt,
    required Expr<String> kind,
    required Expr<String> value,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [recordId, recordCreatedAt, kind, value],
  );

  /// Insert row into the `auditLogAssociations` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `recordCreatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<AuditLogAssociation> upsert({
    required Expr<String> recordId,
    required Expr<DateTime> recordCreatedAt,
    required Expr<String> kind,
    required Expr<String> value,
  }) =>
      insert(
            recordId: recordId,
            recordCreatedAt: recordCreatedAt,
            kind: kind,
            value: value,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) =>
                set(recordCreatedAt: excluded.recordCreatedAt),
          );

  /// Insert row into the `auditLogAssociations` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<AuditLogAssociation> insertValue({
    required String recordId,
    required DateTime recordCreatedAt,
    required String kind,
    required String value,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      recordId.asExpr,
      recordCreatedAt.asExpr,
      kind.asExpr,
      value.asExpr,
    ],
  );

  /// Insert row into the `auditLogAssociations` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `recordCreatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<AuditLogAssociation> upsertValue({
    required String recordId,
    required DateTime recordCreatedAt,
    required String kind,
    required String value,
  }) =>
      insertValue(
            recordId: recordId,
            recordCreatedAt: recordCreatedAt,
            kind: kind,
            value: value,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) =>
                set(recordCreatedAt: excluded.recordCreatedAt),
          );

  /// Bulk insert rows into the `auditLogAssociations` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<AuditLogAssociation> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) recordId,
    required DateTime Function(T row) recordCreatedAt,
    required String Function(T row) kind,
    required String Function(T row) value,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [recordId, recordCreatedAt, kind, value],
  );

  /// Delete a single row from the `auditLogAssociations` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<AuditLogAssociation> delete(
    String recordId,
    String kind,
    String value,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(recordId, kind, value),
    _$AuditLogAssociation._$table,
  );
}

/// Extension methods for building queries against the `auditLogAssociations` table.
extension QueryAuditLogAssociationExt on Query<(Expr<AuditLogAssociation>,)> {
  /// Lookup a single row in `auditLogAssociations` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<AuditLogAssociation>,)> byKey(
    String recordId,
    String kind,
    String value,
  ) => where(
    (auditLogAssociation) =>
        auditLogAssociation.recordId.equalsValue(recordId) &
        auditLogAssociation.kind.equalsValue(kind) &
        auditLogAssociation.value.equalsValue(value),
  ).first;

  /// Update all rows in the `auditLogAssociations` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<AuditLogAssociation> update(
    UpdateSet<AuditLogAssociation> Function(
      Expr<AuditLogAssociation> auditLogAssociation,
      UpdateSet<AuditLogAssociation> Function({
        Expr<String> recordId,
        Expr<DateTime> recordCreatedAt,
        Expr<String> kind,
        Expr<String> value,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<AuditLogAssociation>(
    this,
    _$AuditLogAssociation._$table,
    (auditLogAssociation) => updateBuilder(
      auditLogAssociation,
      ({
        Expr<String>? recordId,
        Expr<DateTime>? recordCreatedAt,
        Expr<String>? kind,
        Expr<String>? value,
      }) => $ForGeneratedCode.buildUpdate<AuditLogAssociation>([
        recordId,
        recordCreatedAt,
        kind,
        value,
      ]),
    ),
  );

  /// Delete all rows in the `auditLogAssociations` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<AuditLogAssociation> delete() =>
      $ForGeneratedCode.delete(this, _$AuditLogAssociation._$table);
}

/// Extension methods for building point queries against the `auditLogAssociations` table.
extension QuerySingleAuditLogAssociationExt
    on QuerySingle<(Expr<AuditLogAssociation>,)> {
  /// Update the row (if any) in the `auditLogAssociations` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<AuditLogAssociation> update(
    UpdateSet<AuditLogAssociation> Function(
      Expr<AuditLogAssociation> auditLogAssociation,
      UpdateSet<AuditLogAssociation> Function({
        Expr<String> recordId,
        Expr<DateTime> recordCreatedAt,
        Expr<String> kind,
        Expr<String> value,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<AuditLogAssociation>(
    this,
    _$AuditLogAssociation._$table,
    (auditLogAssociation) => updateBuilder(
      auditLogAssociation,
      ({
        Expr<String>? recordId,
        Expr<DateTime>? recordCreatedAt,
        Expr<String>? kind,
        Expr<String>? value,
      }) => $ForGeneratedCode.buildUpdate<AuditLogAssociation>([
        recordId,
        recordCreatedAt,
        kind,
        value,
      ]),
    ),
  );

  /// Delete the row (if any) in the `auditLogAssociations` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<AuditLogAssociation> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$AuditLogAssociation._$table);
}

/// Extension methods for expressions on a row in the `auditLogAssociations` table.
extension ExpressionAuditLogAssociationExt on Expr<AuditLogAssociation> {
  Expr<String> get recordId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Same as the parent's createAt column.
  Expr<DateTime> get recordCreatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// One of [AuditLogAssociationKind]'s values - matching the corresponding
  /// `AuditLogRecord` field name.
  Expr<String> get kind =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The associated id: userId, package name, `package/version`, or
  /// publisherId - depending on [kind].
  Expr<String> get value =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `auditLogRecords` referenced in
  /// [recordId].
  ///
  /// The gets the row from table `auditLogRecords` where
  /// [AuditLogRecordRow.id]
  /// is equal to [recordId].
  Expr<AuditLogRecordRow> get record => $ForGeneratedCode
      .subqueryTable(_$AuditLogRecordRow._$table)
      .where((r) => r.id.equalsUnlessNull(recordId))
      .first
      .asNotNull();
}

extension ExpressionNullableAuditLogAssociationExt
    on Expr<AuditLogAssociation?> {
  Expr<String?> get recordId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Same as the parent's createAt column.
  Expr<DateTime?> get recordCreatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// One of [AuditLogAssociationKind]'s values - matching the corresponding
  /// `AuditLogRecord` field name.
  Expr<String?> get kind =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The associated id: userId, package name, `package/version`, or
  /// publisherId - depending on [kind].
  Expr<String?> get value =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `auditLogRecords` referenced in
  /// [recordId].
  ///
  /// The gets the row from table `auditLogRecords` where
  /// [AuditLogRecordRow.id]
  /// is equal to [recordId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<AuditLogRecordRow?> get record => $ForGeneratedCode
      .subqueryTable(_$AuditLogRecordRow._$table)
      .where((r) => r.id.equalsUnlessNull(recordId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() =>
      recordId.isNotNull() & kind.isNotNull() & value.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinAuditLogAssociationAuditLogRecordRowExt
    on InnerJoin<(Expr<AuditLogAssociation>,), (Expr<AuditLogRecordRow>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogAssociation.recordId] = [AuditLogRecordRow.id].
  Query<(Expr<AuditLogAssociation>, Expr<AuditLogRecordRow>)> usingRecord() =>
      on((a, b) => b.id.equalsUnlessNull(a.recordId));
}

extension LeftJoinAuditLogAssociationAuditLogRecordRowExt
    on LeftJoin<(Expr<AuditLogAssociation>,), (Expr<AuditLogRecordRow>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogAssociation.recordId] = [AuditLogRecordRow.id].
  Query<(Expr<AuditLogAssociation>, Expr<AuditLogRecordRow?>)> usingRecord() =>
      on((a, b) => b.id.equalsUnlessNull(a.recordId));
}

extension RightJoinAuditLogAssociationAuditLogRecordRowExt
    on RightJoin<(Expr<AuditLogAssociation>,), (Expr<AuditLogRecordRow>,)> {
  /// Join using the `record` _foreign key_.
  ///
  /// This will match rows where [AuditLogAssociation.recordId] = [AuditLogRecordRow.id].
  Query<(Expr<AuditLogAssociation?>, Expr<AuditLogRecordRow>)> usingRecord() =>
      on((a, b) => b.id.equalsUnlessNull(a.recordId));
}

/// `Table<AuditLogAssociation>` conflict targets for use with `.onConflict`.
enum AuditLogAssociationConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `recordId`, `kind`, `value`.
  primaryKey(['record_id', 'kind', 'value']);

  const AuditLogAssociationConflict(this._fields);

  final List<String> _fields;
}

extension InsertAuditLogAssociationExt on Insert<AuditLogAssociation> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((auditLogAssociation, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<AuditLogAssociation> onConflict(
    AuditLogAssociationConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictAuditLogAssociationExt
    on InsertOnConflict<AuditLogAssociation> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `auditLogAssociation` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<AuditLogAssociation> update(
    UpdateSet<AuditLogAssociation> Function(
      Expr<AuditLogAssociation> auditLogAssociation,
      Expr<AuditLogAssociation> excluded,
      UpdateSet<AuditLogAssociation> Function({
        Expr<String> recordId,
        Expr<DateTime> recordCreatedAt,
        Expr<String> kind,
        Expr<String> value,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<AuditLogAssociation>(
    this,
    (auditLogAssociation, excluded) => updateBuilder(
      auditLogAssociation,
      excluded,
      ({
        Expr<String>? recordId,
        Expr<DateTime>? recordCreatedAt,
        Expr<String>? kind,
        Expr<String>? value,
      }) => $ForGeneratedCode.buildUpdate<AuditLogAssociation>([
        recordId,
        recordCreatedAt,
        kind,
        value,
      ]),
    ),
  );
}

extension InsertSingleAuditLogAssociationExt
    on InsertSingle<AuditLogAssociation> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((auditLogAssociation, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<AuditLogAssociation> onConflict(
    AuditLogAssociationConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleAuditLogAssociationExt
    on InsertOnConflictSingle<AuditLogAssociation> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `auditLogAssociation` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<AuditLogAssociation> update(
    UpdateSet<AuditLogAssociation> Function(
      Expr<AuditLogAssociation> auditLogAssociation,
      Expr<AuditLogAssociation> excluded,
      UpdateSet<AuditLogAssociation> Function({
        Expr<String> recordId,
        Expr<DateTime> recordCreatedAt,
        Expr<String> kind,
        Expr<String> value,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<AuditLogAssociation>(
    this,
    (auditLogAssociation, excluded) => updateBuilder(
      auditLogAssociation,
      excluded,
      ({
        Expr<String>? recordId,
        Expr<DateTime>? recordCreatedAt,
        Expr<String>? kind,
        Expr<String>? value,
      }) => $ForGeneratedCode.buildUpdate<AuditLogAssociation>([
        recordId,
        recordCreatedAt,
        kind,
        value,
      ]),
    ),
  );
}

final class _$ConsentRow extends ConsentRow {
  _$ConsentRow._(
    this.id,
    this.email,
    this.dedupId,
    this.kind,
    this.argsJson,
    this.fromAgent,
    this.createdAt,
    this.expiresAt,
    this.lastNotifiedAt,
    this.notificationCount,
  );

  @override
  final String id;

  @override
  final String email;

  @override
  final String dedupId;

  @override
  final String kind;

  @override
  final JsonValue argsJson;

  @override
  final String fromAgent;

  @override
  final DateTime createdAt;

  @override
  final DateTime expiresAt;

  @override
  final DateTime? lastNotifiedAt;

  @override
  final int notificationCount;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'consents',
    columns: <String>[
      'id',
      'email',
      'dedup_id',
      'kind',
      'args_json',
      'from_agent',
      'created_at',
      'expires_at',
      'last_notified_at',
      'notification_count',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.integer,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['id'],
    unique: <List<String>>[
      ['dedup_id'],
    ],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['dedup_id'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['expires_at'],
      ),
    ],
    readRow: _$ConsentRow._$fromDatabase,
  );

  static ConsentRow? _$fromDatabase(RowReader row) {
    final id = row.readString();
    final email = row.readString();
    final dedupId = row.readString();
    final kind = row.readString();
    final argsJson = row.readJsonValue();
    final fromAgent = row.readString();
    final createdAt = row.readDateTime();
    final expiresAt = row.readDateTime();
    final lastNotifiedAt = row.readDateTime();
    final notificationCount = row.readInt();
    if (id == null &&
        email == null &&
        dedupId == null &&
        kind == null &&
        argsJson == null &&
        fromAgent == null &&
        createdAt == null &&
        expiresAt == null &&
        lastNotifiedAt == null &&
        notificationCount == null) {
      return null;
    }
    return _$ConsentRow._(
      id!,
      email!,
      dedupId!,
      kind!,
      argsJson!,
      fromAgent!,
      createdAt!,
      expiresAt!,
      lastNotifiedAt,
      notificationCount!,
    );
  }

  @override
  String toString() =>
      'ConsentRow(id: "$id", email: "$email", dedupId: "$dedupId", kind: "$kind", argsJson: "$argsJson", fromAgent: "$fromAgent", createdAt: "$createdAt", expiresAt: "$expiresAt", lastNotifiedAt: "$lastNotifiedAt", notificationCount: "$notificationCount")';
}

/// Extension methods for table defined in [ConsentRow].
extension TableConsentRowExt on Table<ConsentRow> {
  /// Insert row into the `consents` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ConsentRow> insert({
    required Expr<String> id,
    required Expr<String> email,
    required Expr<String> dedupId,
    required Expr<String> kind,
    required Expr<JsonValue> argsJson,
    required Expr<String> fromAgent,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> expiresAt,
    Expr<DateTime?>? lastNotifiedAt,
    required Expr<int> notificationCount,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id,
      email,
      dedupId,
      kind,
      argsJson,
      fromAgent,
      createdAt,
      expiresAt,
      lastNotifiedAt,
      notificationCount,
    ],
  );

  /// Insert row into the `consents` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `email`, `dedupId`, `kind`, `argsJson`, `fromAgent`, `createdAt`, `expiresAt`, `lastNotifiedAt`, `notificationCount`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ConsentRow> upsert({
    required Expr<String> id,
    required Expr<String> email,
    required Expr<String> dedupId,
    required Expr<String> kind,
    required Expr<JsonValue> argsJson,
    required Expr<String> fromAgent,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> expiresAt,
    Expr<DateTime?>? lastNotifiedAt,
    required Expr<int> notificationCount,
  }) =>
      insert(
            id: id,
            email: email,
            dedupId: dedupId,
            kind: kind,
            argsJson: argsJson,
            fromAgent: fromAgent,
            createdAt: createdAt,
            expiresAt: expiresAt,
            lastNotifiedAt: lastNotifiedAt,
            notificationCount: notificationCount,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              email: excluded.email,
              dedupId: excluded.dedupId,
              kind: excluded.kind,
              argsJson: excluded.argsJson,
              fromAgent: excluded.fromAgent,
              createdAt: excluded.createdAt,
              expiresAt: excluded.expiresAt,
              lastNotifiedAt: excluded.lastNotifiedAt,
              notificationCount: excluded.notificationCount,
            ),
          );

  /// Insert row into the `consents` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ConsentRow> insertValue({
    required String id,
    required String email,
    required String dedupId,
    required String kind,
    required JsonValue argsJson,
    required String fromAgent,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? lastNotifiedAt,
    required int notificationCount,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id.asExpr,
      email.asExpr,
      dedupId.asExpr,
      kind.asExpr,
      argsJson.asExpr,
      fromAgent.asExpr,
      createdAt.asExpr,
      expiresAt.asExpr,
      lastNotifiedAt.asExpr,
      notificationCount.asExpr,
    ],
  );

  /// Insert row into the `consents` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `email`, `dedupId`, `kind`, `argsJson`, `fromAgent`, `createdAt`, `expiresAt`, `lastNotifiedAt`, `notificationCount`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ConsentRow> upsertValue({
    required String id,
    required String email,
    required String dedupId,
    required String kind,
    required JsonValue argsJson,
    required String fromAgent,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? lastNotifiedAt,
    required int notificationCount,
  }) =>
      insertValue(
            id: id,
            email: email,
            dedupId: dedupId,
            kind: kind,
            argsJson: argsJson,
            fromAgent: fromAgent,
            createdAt: createdAt,
            expiresAt: expiresAt,
            lastNotifiedAt: lastNotifiedAt,
            notificationCount: notificationCount,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              email: excluded.email,
              dedupId: excluded.dedupId,
              kind: excluded.kind,
              argsJson: excluded.argsJson,
              fromAgent: excluded.fromAgent,
              createdAt: excluded.createdAt,
              expiresAt: excluded.expiresAt,
              lastNotifiedAt: excluded.lastNotifiedAt,
              notificationCount: excluded.notificationCount,
            ),
          );

  /// Bulk insert rows into the `consents` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<ConsentRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) id,
    required String Function(T row) email,
    required String Function(T row) dedupId,
    required String Function(T row) kind,
    required JsonValue Function(T row) argsJson,
    required String Function(T row) fromAgent,
    required DateTime Function(T row) createdAt,
    required DateTime Function(T row) expiresAt,
    DateTime? Function(T row)? lastNotifiedAt,
    required int Function(T row) notificationCount,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      id,
      email,
      dedupId,
      kind,
      argsJson,
      fromAgent,
      createdAt,
      expiresAt,
      lastNotifiedAt,
      notificationCount,
    ],
  );

  /// Delete a single row from the `consents` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<ConsentRow> delete(String id) =>
      $ForGeneratedCode.deleteSingle(byKey(id), _$ConsentRow._$table);
}

/// Extension methods for building queries against the `consents` table.
extension QueryConsentRowExt on Query<(Expr<ConsentRow>,)> {
  /// Lookup a single row in `consents` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<ConsentRow>,)> byKey(String id) =>
      where((consentRow) => consentRow.id.equalsValue(id)).first;

  /// Update all rows in the `consents` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<ConsentRow> update(
    UpdateSet<ConsentRow> Function(
      Expr<ConsentRow> consentRow,
      UpdateSet<ConsentRow> Function({
        Expr<String> id,
        Expr<String> email,
        Expr<String> dedupId,
        Expr<String> kind,
        Expr<JsonValue> argsJson,
        Expr<String> fromAgent,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<DateTime?> lastNotifiedAt,
        Expr<int> notificationCount,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<ConsentRow>(
    this,
    _$ConsentRow._$table,
    (consentRow) => updateBuilder(
      consentRow,
      ({
        Expr<String>? id,
        Expr<String>? email,
        Expr<String>? dedupId,
        Expr<String>? kind,
        Expr<JsonValue>? argsJson,
        Expr<String>? fromAgent,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<DateTime?>? lastNotifiedAt,
        Expr<int>? notificationCount,
      }) => $ForGeneratedCode.buildUpdate<ConsentRow>([
        id,
        email,
        dedupId,
        kind,
        argsJson,
        fromAgent,
        createdAt,
        expiresAt,
        lastNotifiedAt,
        notificationCount,
      ]),
    ),
  );

  /// Lookup a single row in `consents` table using the
  /// `dedupId` field
  ///
  /// We know that lookup by the `dedupId` field returns
  /// at-most one row because the [Unique] annotation in [ConsentRow].
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<ConsentRow>,)> byDedupId(String dedupId) =>
      where((consentRow) => consentRow.dedupId.equalsValue(dedupId)).first;

  /// Delete all rows in the `consents` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<ConsentRow> delete() =>
      $ForGeneratedCode.delete(this, _$ConsentRow._$table);
}

/// Extension methods for building point queries against the `consents` table.
extension QuerySingleConsentRowExt on QuerySingle<(Expr<ConsentRow>,)> {
  /// Update the row (if any) in the `consents` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<ConsentRow> update(
    UpdateSet<ConsentRow> Function(
      Expr<ConsentRow> consentRow,
      UpdateSet<ConsentRow> Function({
        Expr<String> id,
        Expr<String> email,
        Expr<String> dedupId,
        Expr<String> kind,
        Expr<JsonValue> argsJson,
        Expr<String> fromAgent,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<DateTime?> lastNotifiedAt,
        Expr<int> notificationCount,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<ConsentRow>(
    this,
    _$ConsentRow._$table,
    (consentRow) => updateBuilder(
      consentRow,
      ({
        Expr<String>? id,
        Expr<String>? email,
        Expr<String>? dedupId,
        Expr<String>? kind,
        Expr<JsonValue>? argsJson,
        Expr<String>? fromAgent,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<DateTime?>? lastNotifiedAt,
        Expr<int>? notificationCount,
      }) => $ForGeneratedCode.buildUpdate<ConsentRow>([
        id,
        email,
        dedupId,
        kind,
        argsJson,
        fromAgent,
        createdAt,
        expiresAt,
        lastNotifiedAt,
        notificationCount,
      ]),
    ),
  );

  /// Delete the row (if any) in the `consents` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<ConsentRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$ConsentRow._$table);
}

/// Extension methods for expressions on a row in the `consents` table.
extension ExpressionConsentRowExt on Expr<ConsentRow> {
  /// The consent id (a ULID).
  Expr<String> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get email =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Used to detect duplicate invites.
  Expr<String> get dedupId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// One of the `ConsentKind` values.
  Expr<String> get kind =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The arguments for the consent, a JSON array of strings.
  Expr<JsonValue> get argsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// May be an `User.userId` or `support@pub.dev`.
  Expr<String> get fromAgent =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  Expr<DateTime> get expiresAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get lastNotifiedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  Expr<int> get notificationCount =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.integer);
}

extension ExpressionNullableConsentRowExt on Expr<ConsentRow?> {
  /// The consent id (a ULID).
  Expr<String?> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get email =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Used to detect duplicate invites.
  Expr<String?> get dedupId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// One of the `ConsentKind` values.
  Expr<String?> get kind =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The arguments for the consent, a JSON array of strings.
  Expr<JsonValue?> get argsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// May be an `User.userId` or `support@pub.dev`.
  Expr<String?> get fromAgent =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get expiresAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get lastNotifiedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  Expr<int?> get notificationCount =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.integer);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => id.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<ConsentRow>` conflict targets for use with `.onConflict`.
enum ConsentRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `id`.
  primaryKey(['id']),

  /// `dedupId` conflict.
  ///
  /// Due to violation of the `UNIQUE` constraint on
  /// `dedupId`.
  ///
  /// Thus, the conflicting row has matching values for these fields.
  dedupId(['dedup_id']);

  const ConsentRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertConsentRowExt on Insert<ConsentRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((consentRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<ConsentRow> onConflict(ConsentRowConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictConsentRowExt on InsertOnConflict<ConsentRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `consentRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<ConsentRow> update(
    UpdateSet<ConsentRow> Function(
      Expr<ConsentRow> consentRow,
      Expr<ConsentRow> excluded,
      UpdateSet<ConsentRow> Function({
        Expr<String> id,
        Expr<String> email,
        Expr<String> dedupId,
        Expr<String> kind,
        Expr<JsonValue> argsJson,
        Expr<String> fromAgent,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<DateTime?> lastNotifiedAt,
        Expr<int> notificationCount,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<ConsentRow>(
    this,
    (consentRow, excluded) => updateBuilder(
      consentRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<String>? email,
        Expr<String>? dedupId,
        Expr<String>? kind,
        Expr<JsonValue>? argsJson,
        Expr<String>? fromAgent,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<DateTime?>? lastNotifiedAt,
        Expr<int>? notificationCount,
      }) => $ForGeneratedCode.buildUpdate<ConsentRow>([
        id,
        email,
        dedupId,
        kind,
        argsJson,
        fromAgent,
        createdAt,
        expiresAt,
        lastNotifiedAt,
        notificationCount,
      ]),
    ),
  );
}

extension InsertSingleConsentRowExt on InsertSingle<ConsentRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((consentRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<ConsentRow> onConflict(ConsentRowConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleConsentRowExt
    on InsertOnConflictSingle<ConsentRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `consentRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<ConsentRow> update(
    UpdateSet<ConsentRow> Function(
      Expr<ConsentRow> consentRow,
      Expr<ConsentRow> excluded,
      UpdateSet<ConsentRow> Function({
        Expr<String> id,
        Expr<String> email,
        Expr<String> dedupId,
        Expr<String> kind,
        Expr<JsonValue> argsJson,
        Expr<String> fromAgent,
        Expr<DateTime> createdAt,
        Expr<DateTime> expiresAt,
        Expr<DateTime?> lastNotifiedAt,
        Expr<int> notificationCount,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<ConsentRow>(
    this,
    (consentRow, excluded) => updateBuilder(
      consentRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<String>? email,
        Expr<String>? dedupId,
        Expr<String>? kind,
        Expr<JsonValue>? argsJson,
        Expr<String>? fromAgent,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? expiresAt,
        Expr<DateTime?>? lastNotifiedAt,
        Expr<int>? notificationCount,
      }) => $ForGeneratedCode.buildUpdate<ConsentRow>([
        id,
        email,
        dedupId,
        kind,
        argsJson,
        fromAgent,
        createdAt,
        expiresAt,
        lastNotifiedAt,
        notificationCount,
      ]),
    ),
  );
}

final class _$OutgoingEmailRow extends OutgoingEmailRow {
  _$OutgoingEmailRow._(
    this.id,
    this.createdAt,
    this.attempts,
    this.lastAttemptedAt,
    this.claimId,
    this.pendingAt,
    this.fromEmail,
    this.recipientEmailsJson,
    this.subject,
    this.bodyText,
    this.bodyHtml,
  );

  @override
  final String id;

  @override
  final DateTime createdAt;

  @override
  final int attempts;

  @override
  final DateTime? lastAttemptedAt;

  @override
  final String? claimId;

  @override
  final DateTime pendingAt;

  @override
  final String fromEmail;

  @override
  final JsonValue recipientEmailsJson;

  @override
  final String subject;

  @override
  final String bodyText;

  @override
  final String bodyHtml;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'outgoing_emails',
    columns: <String>[
      'id',
      'created_at',
      'attempts',
      'last_attempted_at',
      'claim_id',
      'pending_at',
      'from_email',
      'recipient_emails_json',
      'subject',
      'body_text',
      'body_html',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.integer,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['pending_at'],
      ),
    ],
    readRow: _$OutgoingEmailRow._$fromDatabase,
  );

  static OutgoingEmailRow? _$fromDatabase(RowReader row) {
    final id = row.readString();
    final createdAt = row.readDateTime();
    final attempts = row.readInt();
    final lastAttemptedAt = row.readDateTime();
    final claimId = row.readString();
    final pendingAt = row.readDateTime();
    final fromEmail = row.readString();
    final recipientEmailsJson = row.readJsonValue();
    final subject = row.readString();
    final bodyText = row.readString();
    final bodyHtml = row.readString();
    if (id == null &&
        createdAt == null &&
        attempts == null &&
        lastAttemptedAt == null &&
        claimId == null &&
        pendingAt == null &&
        fromEmail == null &&
        recipientEmailsJson == null &&
        subject == null &&
        bodyText == null &&
        bodyHtml == null) {
      return null;
    }
    return _$OutgoingEmailRow._(
      id!,
      createdAt!,
      attempts!,
      lastAttemptedAt,
      claimId,
      pendingAt!,
      fromEmail!,
      recipientEmailsJson!,
      subject!,
      bodyText!,
      bodyHtml!,
    );
  }

  @override
  String toString() =>
      'OutgoingEmailRow(id: "$id", createdAt: "$createdAt", attempts: "$attempts", lastAttemptedAt: "$lastAttemptedAt", claimId: "$claimId", pendingAt: "$pendingAt", fromEmail: "$fromEmail", recipientEmailsJson: "$recipientEmailsJson", subject: "$subject", bodyText: "$bodyText", bodyHtml: "$bodyHtml")';
}

/// Extension methods for table defined in [OutgoingEmailRow].
extension TableOutgoingEmailRowExt on Table<OutgoingEmailRow> {
  /// Insert row into the `outgoingEmails` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<OutgoingEmailRow> insert({
    required Expr<String> id,
    required Expr<DateTime> createdAt,
    required Expr<int> attempts,
    Expr<DateTime?>? lastAttemptedAt,
    Expr<String?>? claimId,
    required Expr<DateTime> pendingAt,
    required Expr<String> fromEmail,
    required Expr<JsonValue> recipientEmailsJson,
    required Expr<String> subject,
    required Expr<String> bodyText,
    required Expr<String> bodyHtml,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id,
      createdAt,
      attempts,
      lastAttemptedAt,
      claimId,
      pendingAt,
      fromEmail,
      recipientEmailsJson,
      subject,
      bodyText,
      bodyHtml,
    ],
  );

  /// Insert row into the `outgoingEmails` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `attempts`, `lastAttemptedAt`, `claimId`, `pendingAt`, `fromEmail`, `recipientEmailsJson`, `subject`, `bodyText`, `bodyHtml`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<OutgoingEmailRow> upsert({
    required Expr<String> id,
    required Expr<DateTime> createdAt,
    required Expr<int> attempts,
    Expr<DateTime?>? lastAttemptedAt,
    Expr<String?>? claimId,
    required Expr<DateTime> pendingAt,
    required Expr<String> fromEmail,
    required Expr<JsonValue> recipientEmailsJson,
    required Expr<String> subject,
    required Expr<String> bodyText,
    required Expr<String> bodyHtml,
  }) =>
      insert(
            id: id,
            createdAt: createdAt,
            attempts: attempts,
            lastAttemptedAt: lastAttemptedAt,
            claimId: claimId,
            pendingAt: pendingAt,
            fromEmail: fromEmail,
            recipientEmailsJson: recipientEmailsJson,
            subject: subject,
            bodyText: bodyText,
            bodyHtml: bodyHtml,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              attempts: excluded.attempts,
              lastAttemptedAt: excluded.lastAttemptedAt,
              claimId: excluded.claimId,
              pendingAt: excluded.pendingAt,
              fromEmail: excluded.fromEmail,
              recipientEmailsJson: excluded.recipientEmailsJson,
              subject: excluded.subject,
              bodyText: excluded.bodyText,
              bodyHtml: excluded.bodyHtml,
            ),
          );

  /// Insert row into the `outgoingEmails` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<OutgoingEmailRow> insertValue({
    required String id,
    required DateTime createdAt,
    required int attempts,
    DateTime? lastAttemptedAt,
    String? claimId,
    required DateTime pendingAt,
    required String fromEmail,
    required JsonValue recipientEmailsJson,
    required String subject,
    required String bodyText,
    required String bodyHtml,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id.asExpr,
      createdAt.asExpr,
      attempts.asExpr,
      lastAttemptedAt.asExpr,
      claimId.asExpr,
      pendingAt.asExpr,
      fromEmail.asExpr,
      recipientEmailsJson.asExpr,
      subject.asExpr,
      bodyText.asExpr,
      bodyHtml.asExpr,
    ],
  );

  /// Insert row into the `outgoingEmails` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `attempts`, `lastAttemptedAt`, `claimId`, `pendingAt`, `fromEmail`, `recipientEmailsJson`, `subject`, `bodyText`, `bodyHtml`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<OutgoingEmailRow> upsertValue({
    required String id,
    required DateTime createdAt,
    required int attempts,
    DateTime? lastAttemptedAt,
    String? claimId,
    required DateTime pendingAt,
    required String fromEmail,
    required JsonValue recipientEmailsJson,
    required String subject,
    required String bodyText,
    required String bodyHtml,
  }) =>
      insertValue(
            id: id,
            createdAt: createdAt,
            attempts: attempts,
            lastAttemptedAt: lastAttemptedAt,
            claimId: claimId,
            pendingAt: pendingAt,
            fromEmail: fromEmail,
            recipientEmailsJson: recipientEmailsJson,
            subject: subject,
            bodyText: bodyText,
            bodyHtml: bodyHtml,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              attempts: excluded.attempts,
              lastAttemptedAt: excluded.lastAttemptedAt,
              claimId: excluded.claimId,
              pendingAt: excluded.pendingAt,
              fromEmail: excluded.fromEmail,
              recipientEmailsJson: excluded.recipientEmailsJson,
              subject: excluded.subject,
              bodyText: excluded.bodyText,
              bodyHtml: excluded.bodyHtml,
            ),
          );

  /// Bulk insert rows into the `outgoingEmails` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<OutgoingEmailRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) id,
    required DateTime Function(T row) createdAt,
    required int Function(T row) attempts,
    DateTime? Function(T row)? lastAttemptedAt,
    String? Function(T row)? claimId,
    required DateTime Function(T row) pendingAt,
    required String Function(T row) fromEmail,
    required JsonValue Function(T row) recipientEmailsJson,
    required String Function(T row) subject,
    required String Function(T row) bodyText,
    required String Function(T row) bodyHtml,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      id,
      createdAt,
      attempts,
      lastAttemptedAt,
      claimId,
      pendingAt,
      fromEmail,
      recipientEmailsJson,
      subject,
      bodyText,
      bodyHtml,
    ],
  );

  /// Delete a single row from the `outgoingEmails` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<OutgoingEmailRow> delete(String id) =>
      $ForGeneratedCode.deleteSingle(byKey(id), _$OutgoingEmailRow._$table);
}

/// Extension methods for building queries against the `outgoingEmails` table.
extension QueryOutgoingEmailRowExt on Query<(Expr<OutgoingEmailRow>,)> {
  /// Lookup a single row in `outgoingEmails` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<OutgoingEmailRow>,)> byKey(String id) =>
      where((outgoingEmailRow) => outgoingEmailRow.id.equalsValue(id)).first;

  /// Update all rows in the `outgoingEmails` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<OutgoingEmailRow> update(
    UpdateSet<OutgoingEmailRow> Function(
      Expr<OutgoingEmailRow> outgoingEmailRow,
      UpdateSet<OutgoingEmailRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<int> attempts,
        Expr<DateTime?> lastAttemptedAt,
        Expr<String?> claimId,
        Expr<DateTime> pendingAt,
        Expr<String> fromEmail,
        Expr<JsonValue> recipientEmailsJson,
        Expr<String> subject,
        Expr<String> bodyText,
        Expr<String> bodyHtml,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<OutgoingEmailRow>(
    this,
    _$OutgoingEmailRow._$table,
    (outgoingEmailRow) => updateBuilder(
      outgoingEmailRow,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<int>? attempts,
        Expr<DateTime?>? lastAttemptedAt,
        Expr<String?>? claimId,
        Expr<DateTime>? pendingAt,
        Expr<String>? fromEmail,
        Expr<JsonValue>? recipientEmailsJson,
        Expr<String>? subject,
        Expr<String>? bodyText,
        Expr<String>? bodyHtml,
      }) => $ForGeneratedCode.buildUpdate<OutgoingEmailRow>([
        id,
        createdAt,
        attempts,
        lastAttemptedAt,
        claimId,
        pendingAt,
        fromEmail,
        recipientEmailsJson,
        subject,
        bodyText,
        bodyHtml,
      ]),
    ),
  );

  /// Delete all rows in the `outgoingEmails` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<OutgoingEmailRow> delete() =>
      $ForGeneratedCode.delete(this, _$OutgoingEmailRow._$table);
}

/// Extension methods for building point queries against the `outgoingEmails` table.
extension QuerySingleOutgoingEmailRowExt
    on QuerySingle<(Expr<OutgoingEmailRow>,)> {
  /// Update the row (if any) in the `outgoingEmails` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<OutgoingEmailRow> update(
    UpdateSet<OutgoingEmailRow> Function(
      Expr<OutgoingEmailRow> outgoingEmailRow,
      UpdateSet<OutgoingEmailRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<int> attempts,
        Expr<DateTime?> lastAttemptedAt,
        Expr<String?> claimId,
        Expr<DateTime> pendingAt,
        Expr<String> fromEmail,
        Expr<JsonValue> recipientEmailsJson,
        Expr<String> subject,
        Expr<String> bodyText,
        Expr<String> bodyHtml,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<OutgoingEmailRow>(
    this,
    _$OutgoingEmailRow._$table,
    (outgoingEmailRow) => updateBuilder(
      outgoingEmailRow,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<int>? attempts,
        Expr<DateTime?>? lastAttemptedAt,
        Expr<String?>? claimId,
        Expr<DateTime>? pendingAt,
        Expr<String>? fromEmail,
        Expr<JsonValue>? recipientEmailsJson,
        Expr<String>? subject,
        Expr<String>? bodyText,
        Expr<String>? bodyHtml,
      }) => $ForGeneratedCode.buildUpdate<OutgoingEmailRow>([
        id,
        createdAt,
        attempts,
        lastAttemptedAt,
        claimId,
        pendingAt,
        fromEmail,
        recipientEmailsJson,
        subject,
        bodyText,
        bodyHtml,
      ]),
    ),
  );

  /// Delete the row (if any) in the `outgoingEmails` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<OutgoingEmailRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$OutgoingEmailRow._$table);
}

/// Extension methods for expressions on a row in the `outgoingEmails` table.
extension ExpressionOutgoingEmailRowExt on Expr<OutgoingEmailRow> {
  Expr<String> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The total number of attempts.
  Expr<int> get attempts =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.integer);

  /// The timestamp of the last attempt.
  Expr<DateTime?> get lastAttemptedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// A random identifier to mark that the message is under processing.
  Expr<String?> get claimId =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// The timestamp of the next attempt.
  Expr<DateTime> get pendingAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The email address of the sender.
  Expr<String> get fromEmail =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The List of  recipient emails as a JSON array of strings.
  Expr<JsonValue> get recipientEmailsJson =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.jsonValue);

  Expr<String> get subject =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  Expr<String> get bodyText =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  Expr<String> get bodyHtml =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);
}

extension ExpressionNullableOutgoingEmailRowExt on Expr<OutgoingEmailRow?> {
  Expr<String?> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The total number of attempts.
  Expr<int?> get attempts =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.integer);

  /// The timestamp of the last attempt.
  Expr<DateTime?> get lastAttemptedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// A random identifier to mark that the message is under processing.
  Expr<String?> get claimId =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// The timestamp of the next attempt.
  Expr<DateTime?> get pendingAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The email address of the sender.
  Expr<String?> get fromEmail =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The List of  recipient emails as a JSON array of strings.
  Expr<JsonValue?> get recipientEmailsJson =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.jsonValue);

  Expr<String?> get subject =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  Expr<String?> get bodyText =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  Expr<String?> get bodyHtml =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => id.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<OutgoingEmailRow>` conflict targets for use with `.onConflict`.
enum OutgoingEmailRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `id`.
  primaryKey(['id']);

  const OutgoingEmailRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertOutgoingEmailRowExt on Insert<OutgoingEmailRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((outgoingEmailRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<OutgoingEmailRow> onConflict(
    OutgoingEmailRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictOutgoingEmailRowExt
    on InsertOnConflict<OutgoingEmailRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `outgoingEmailRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<OutgoingEmailRow> update(
    UpdateSet<OutgoingEmailRow> Function(
      Expr<OutgoingEmailRow> outgoingEmailRow,
      Expr<OutgoingEmailRow> excluded,
      UpdateSet<OutgoingEmailRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<int> attempts,
        Expr<DateTime?> lastAttemptedAt,
        Expr<String?> claimId,
        Expr<DateTime> pendingAt,
        Expr<String> fromEmail,
        Expr<JsonValue> recipientEmailsJson,
        Expr<String> subject,
        Expr<String> bodyText,
        Expr<String> bodyHtml,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<OutgoingEmailRow>(
    this,
    (outgoingEmailRow, excluded) => updateBuilder(
      outgoingEmailRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<int>? attempts,
        Expr<DateTime?>? lastAttemptedAt,
        Expr<String?>? claimId,
        Expr<DateTime>? pendingAt,
        Expr<String>? fromEmail,
        Expr<JsonValue>? recipientEmailsJson,
        Expr<String>? subject,
        Expr<String>? bodyText,
        Expr<String>? bodyHtml,
      }) => $ForGeneratedCode.buildUpdate<OutgoingEmailRow>([
        id,
        createdAt,
        attempts,
        lastAttemptedAt,
        claimId,
        pendingAt,
        fromEmail,
        recipientEmailsJson,
        subject,
        bodyText,
        bodyHtml,
      ]),
    ),
  );
}

extension InsertSingleOutgoingEmailRowExt on InsertSingle<OutgoingEmailRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((outgoingEmailRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<OutgoingEmailRow> onConflict(
    OutgoingEmailRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleOutgoingEmailRowExt
    on InsertOnConflictSingle<OutgoingEmailRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `outgoingEmailRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<OutgoingEmailRow> update(
    UpdateSet<OutgoingEmailRow> Function(
      Expr<OutgoingEmailRow> outgoingEmailRow,
      Expr<OutgoingEmailRow> excluded,
      UpdateSet<OutgoingEmailRow> Function({
        Expr<String> id,
        Expr<DateTime> createdAt,
        Expr<int> attempts,
        Expr<DateTime?> lastAttemptedAt,
        Expr<String?> claimId,
        Expr<DateTime> pendingAt,
        Expr<String> fromEmail,
        Expr<JsonValue> recipientEmailsJson,
        Expr<String> subject,
        Expr<String> bodyText,
        Expr<String> bodyHtml,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<OutgoingEmailRow>(
    this,
    (outgoingEmailRow, excluded) => updateBuilder(
      outgoingEmailRow,
      excluded,
      ({
        Expr<String>? id,
        Expr<DateTime>? createdAt,
        Expr<int>? attempts,
        Expr<DateTime?>? lastAttemptedAt,
        Expr<String?>? claimId,
        Expr<DateTime>? pendingAt,
        Expr<String>? fromEmail,
        Expr<JsonValue>? recipientEmailsJson,
        Expr<String>? subject,
        Expr<String>? bodyText,
        Expr<String>? bodyHtml,
      }) => $ForGeneratedCode.buildUpdate<OutgoingEmailRow>([
        id,
        createdAt,
        attempts,
        lastAttemptedAt,
        claimId,
        pendingAt,
        fromEmail,
        recipientEmailsJson,
        subject,
        bodyText,
        bodyHtml,
      ]),
    ),
  );
}

final class _$GlobalLockState extends GlobalLockState {
  _$GlobalLockState._(this.lockId, this.claimId, this.lockedUntil);

  @override
  final String lockId;

  @override
  final String claimId;

  @override
  final DateTime lockedUntil;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'global_lock_states',
    columns: <String>['lock_id', 'claim_id', 'locked_until'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['lock_id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$GlobalLockState._$fromDatabase,
  );

  static GlobalLockState? _$fromDatabase(RowReader row) {
    final lockId = row.readString();
    final claimId = row.readString();
    final lockedUntil = row.readDateTime();
    if (lockId == null && claimId == null && lockedUntil == null) {
      return null;
    }
    return _$GlobalLockState._(lockId!, claimId!, lockedUntil!);
  }

  @override
  String toString() =>
      'GlobalLockState(lockId: "$lockId", claimId: "$claimId", lockedUntil: "$lockedUntil")';
}

/// Extension methods for table defined in [GlobalLockState].
extension TableGlobalLockStateExt on Table<GlobalLockState> {
  /// Insert row into the `globalLockStates` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<GlobalLockState> insert({
    required Expr<String> lockId,
    required Expr<String> claimId,
    required Expr<DateTime> lockedUntil,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [lockId, claimId, lockedUntil],
  );

  /// Insert row into the `globalLockStates` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `claimId`, `lockedUntil`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<GlobalLockState> upsert({
    required Expr<String> lockId,
    required Expr<String> claimId,
    required Expr<DateTime> lockedUntil,
  }) => insert(lockId: lockId, claimId: claimId, lockedUntil: lockedUntil)
      .onConflict(.primaryKey)
      .update(
        (_, excluded, set) =>
            set(claimId: excluded.claimId, lockedUntil: excluded.lockedUntil),
      );

  /// Insert row into the `globalLockStates` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<GlobalLockState> insertValue({
    required String lockId,
    required String claimId,
    required DateTime lockedUntil,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [lockId.asExpr, claimId.asExpr, lockedUntil.asExpr],
  );

  /// Insert row into the `globalLockStates` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `claimId`, `lockedUntil`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<GlobalLockState> upsertValue({
    required String lockId,
    required String claimId,
    required DateTime lockedUntil,
  }) => insertValue(lockId: lockId, claimId: claimId, lockedUntil: lockedUntil)
      .onConflict(.primaryKey)
      .update(
        (_, excluded, set) =>
            set(claimId: excluded.claimId, lockedUntil: excluded.lockedUntil),
      );

  /// Bulk insert rows into the `globalLockStates` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<GlobalLockState> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) lockId,
    required String Function(T row) claimId,
    required DateTime Function(T row) lockedUntil,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [lockId, claimId, lockedUntil],
  );

  /// Delete a single row from the `globalLockStates` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<GlobalLockState> delete(String lockId) =>
      $ForGeneratedCode.deleteSingle(byKey(lockId), _$GlobalLockState._$table);
}

/// Extension methods for building queries against the `globalLockStates` table.
extension QueryGlobalLockStateExt on Query<(Expr<GlobalLockState>,)> {
  /// Lookup a single row in `globalLockStates` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<GlobalLockState>,)> byKey(String lockId) => where(
    (globalLockState) => globalLockState.lockId.equalsValue(lockId),
  ).first;

  /// Update all rows in the `globalLockStates` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<GlobalLockState> update(
    UpdateSet<GlobalLockState> Function(
      Expr<GlobalLockState> globalLockState,
      UpdateSet<GlobalLockState> Function({
        Expr<String> lockId,
        Expr<String> claimId,
        Expr<DateTime> lockedUntil,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<GlobalLockState>(
    this,
    _$GlobalLockState._$table,
    (globalLockState) => updateBuilder(
      globalLockState,
      ({
        Expr<String>? lockId,
        Expr<String>? claimId,
        Expr<DateTime>? lockedUntil,
      }) => $ForGeneratedCode.buildUpdate<GlobalLockState>([
        lockId,
        claimId,
        lockedUntil,
      ]),
    ),
  );

  /// Delete all rows in the `globalLockStates` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<GlobalLockState> delete() =>
      $ForGeneratedCode.delete(this, _$GlobalLockState._$table);
}

/// Extension methods for building point queries against the `globalLockStates` table.
extension QuerySingleGlobalLockStateExt
    on QuerySingle<(Expr<GlobalLockState>,)> {
  /// Update the row (if any) in the `globalLockStates` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<GlobalLockState> update(
    UpdateSet<GlobalLockState> Function(
      Expr<GlobalLockState> globalLockState,
      UpdateSet<GlobalLockState> Function({
        Expr<String> lockId,
        Expr<String> claimId,
        Expr<DateTime> lockedUntil,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<GlobalLockState>(
    this,
    _$GlobalLockState._$table,
    (globalLockState) => updateBuilder(
      globalLockState,
      ({
        Expr<String>? lockId,
        Expr<String>? claimId,
        Expr<DateTime>? lockedUntil,
      }) => $ForGeneratedCode.buildUpdate<GlobalLockState>([
        lockId,
        claimId,
        lockedUntil,
      ]),
    ),
  );

  /// Delete the row (if any) in the `globalLockStates` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<GlobalLockState> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$GlobalLockState._$table);
}

/// Extension methods for expressions on a row in the `globalLockStates` table.
extension ExpressionGlobalLockStateExt on Expr<GlobalLockState> {
  /// The id of the lock.
  Expr<String> get lockId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Unique ULID identifying the claim currently holding the lock.
  ///
  /// Empty, if not currently locked.
  Expr<String> get claimId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The point in time at which the lock becomes free again.
  Expr<DateTime> get lockedUntil =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);
}

extension ExpressionNullableGlobalLockStateExt on Expr<GlobalLockState?> {
  /// The id of the lock.
  Expr<String?> get lockId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Unique ULID identifying the claim currently holding the lock.
  ///
  /// Empty, if not currently locked.
  Expr<String?> get claimId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The point in time at which the lock becomes free again.
  Expr<DateTime?> get lockedUntil =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => lockId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<GlobalLockState>` conflict targets for use with `.onConflict`.
enum GlobalLockStateConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `lockId`.
  primaryKey(['lock_id']);

  const GlobalLockStateConflict(this._fields);

  final List<String> _fields;
}

extension InsertGlobalLockStateExt on Insert<GlobalLockState> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((globalLockState, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<GlobalLockState> onConflict(
    GlobalLockStateConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictGlobalLockStateExt
    on InsertOnConflict<GlobalLockState> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `globalLockState` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<GlobalLockState> update(
    UpdateSet<GlobalLockState> Function(
      Expr<GlobalLockState> globalLockState,
      Expr<GlobalLockState> excluded,
      UpdateSet<GlobalLockState> Function({
        Expr<String> lockId,
        Expr<String> claimId,
        Expr<DateTime> lockedUntil,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<GlobalLockState>(
    this,
    (globalLockState, excluded) => updateBuilder(
      globalLockState,
      excluded,
      ({
        Expr<String>? lockId,
        Expr<String>? claimId,
        Expr<DateTime>? lockedUntil,
      }) => $ForGeneratedCode.buildUpdate<GlobalLockState>([
        lockId,
        claimId,
        lockedUntil,
      ]),
    ),
  );
}

extension InsertSingleGlobalLockStateExt on InsertSingle<GlobalLockState> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((globalLockState, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<GlobalLockState> onConflict(
    GlobalLockStateConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleGlobalLockStateExt
    on InsertOnConflictSingle<GlobalLockState> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `globalLockState` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<GlobalLockState> update(
    UpdateSet<GlobalLockState> Function(
      Expr<GlobalLockState> globalLockState,
      Expr<GlobalLockState> excluded,
      UpdateSet<GlobalLockState> Function({
        Expr<String> lockId,
        Expr<String> claimId,
        Expr<DateTime> lockedUntil,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<GlobalLockState>(
    this,
    (globalLockState, excluded) => updateBuilder(
      globalLockState,
      excluded,
      ({
        Expr<String>? lockId,
        Expr<String>? claimId,
        Expr<DateTime>? lockedUntil,
      }) => $ForGeneratedCode.buildUpdate<GlobalLockState>([
        lockId,
        claimId,
        lockedUntil,
      ]),
    ),
  );
}

final class _$ModerationCaseRow extends ModerationCaseRow {
  _$ModerationCaseRow._(
    this.caseId,
    this.reporterEmail,
    this.openedAt,
    this.resolvedAt,
    this.source,
    this.kind,
    this.subject,
    this.url,
    this.appealedCaseId,
    this.isSubjectOwner,
    this.status,
    this.grounds,
    this.violation,
    this.reason,
  );

  @override
  final String caseId;

  @override
  final String reporterEmail;

  @override
  final DateTime openedAt;

  @override
  final DateTime? resolvedAt;

  @override
  final String source;

  @override
  final String kind;

  @override
  final String subject;

  @override
  final String? url;

  @override
  final String? appealedCaseId;

  @override
  final bool isSubjectOwner;

  @override
  final String status;

  @override
  final String? grounds;

  @override
  final String? violation;

  @override
  final String? reason;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'moderation_cases',
    columns: <String>[
      'case_id',
      'reporter_email',
      'opened_at',
      'resolved_at',
      'source',
      'kind',
      'subject',
      'url',
      'appealed_case_id',
      'is_subject_owner',
      'status',
      'grounds',
      'violation',
      'reason',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['case_id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['subject'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['appealed_case_id'],
      ),
    ],
    readRow: _$ModerationCaseRow._$fromDatabase,
  );

  static ModerationCaseRow? _$fromDatabase(RowReader row) {
    final caseId = row.readString();
    final reporterEmail = row.readString();
    final openedAt = row.readDateTime();
    final resolvedAt = row.readDateTime();
    final source = row.readString();
    final kind = row.readString();
    final subject = row.readString();
    final url = row.readString();
    final appealedCaseId = row.readString();
    final isSubjectOwner = row.readBool();
    final status = row.readString();
    final grounds = row.readString();
    final violation = row.readString();
    final reason = row.readString();
    if (caseId == null &&
        reporterEmail == null &&
        openedAt == null &&
        resolvedAt == null &&
        source == null &&
        kind == null &&
        subject == null &&
        url == null &&
        appealedCaseId == null &&
        isSubjectOwner == null &&
        status == null &&
        grounds == null &&
        violation == null &&
        reason == null) {
      return null;
    }
    return _$ModerationCaseRow._(
      caseId!,
      reporterEmail!,
      openedAt!,
      resolvedAt,
      source!,
      kind!,
      subject!,
      url,
      appealedCaseId,
      isSubjectOwner!,
      status!,
      grounds,
      violation,
      reason,
    );
  }

  @override
  String toString() =>
      'ModerationCaseRow(caseId: "$caseId", reporterEmail: "$reporterEmail", openedAt: "$openedAt", resolvedAt: "$resolvedAt", source: "$source", kind: "$kind", subject: "$subject", url: "$url", appealedCaseId: "$appealedCaseId", isSubjectOwner: "$isSubjectOwner", status: "$status", grounds: "$grounds", violation: "$violation", reason: "$reason")';
}

/// Extension methods for table defined in [ModerationCaseRow].
extension TableModerationCaseRowExt on Table<ModerationCaseRow> {
  /// Insert row into the `moderationCases` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ModerationCaseRow> insert({
    required Expr<String> caseId,
    required Expr<String> reporterEmail,
    required Expr<DateTime> openedAt,
    Expr<DateTime?>? resolvedAt,
    required Expr<String> source,
    required Expr<String> kind,
    required Expr<String> subject,
    Expr<String?>? url,
    Expr<String?>? appealedCaseId,
    required Expr<bool> isSubjectOwner,
    required Expr<String> status,
    Expr<String?>? grounds,
    Expr<String?>? violation,
    Expr<String?>? reason,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      caseId,
      reporterEmail,
      openedAt,
      resolvedAt,
      source,
      kind,
      subject,
      url,
      appealedCaseId,
      isSubjectOwner,
      status,
      grounds,
      violation,
      reason,
    ],
  );

  /// Insert row into the `moderationCases` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `reporterEmail`, `openedAt`, `resolvedAt`, `source`, `kind`, `subject`, `url`, `appealedCaseId`, `isSubjectOwner`, `status`, `grounds`, `violation`, `reason`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ModerationCaseRow> upsert({
    required Expr<String> caseId,
    required Expr<String> reporterEmail,
    required Expr<DateTime> openedAt,
    Expr<DateTime?>? resolvedAt,
    required Expr<String> source,
    required Expr<String> kind,
    required Expr<String> subject,
    Expr<String?>? url,
    Expr<String?>? appealedCaseId,
    required Expr<bool> isSubjectOwner,
    required Expr<String> status,
    Expr<String?>? grounds,
    Expr<String?>? violation,
    Expr<String?>? reason,
  }) =>
      insert(
            caseId: caseId,
            reporterEmail: reporterEmail,
            openedAt: openedAt,
            resolvedAt: resolvedAt,
            source: source,
            kind: kind,
            subject: subject,
            url: url,
            appealedCaseId: appealedCaseId,
            isSubjectOwner: isSubjectOwner,
            status: status,
            grounds: grounds,
            violation: violation,
            reason: reason,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              reporterEmail: excluded.reporterEmail,
              openedAt: excluded.openedAt,
              resolvedAt: excluded.resolvedAt,
              source: excluded.source,
              kind: excluded.kind,
              subject: excluded.subject,
              url: excluded.url,
              appealedCaseId: excluded.appealedCaseId,
              isSubjectOwner: excluded.isSubjectOwner,
              status: excluded.status,
              grounds: excluded.grounds,
              violation: excluded.violation,
              reason: excluded.reason,
            ),
          );

  /// Insert row into the `moderationCases` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ModerationCaseRow> insertValue({
    required String caseId,
    required String reporterEmail,
    required DateTime openedAt,
    DateTime? resolvedAt,
    required String source,
    required String kind,
    required String subject,
    String? url,
    String? appealedCaseId,
    required bool isSubjectOwner,
    required String status,
    String? grounds,
    String? violation,
    String? reason,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      caseId.asExpr,
      reporterEmail.asExpr,
      openedAt.asExpr,
      resolvedAt.asExpr,
      source.asExpr,
      kind.asExpr,
      subject.asExpr,
      url.asExpr,
      appealedCaseId.asExpr,
      isSubjectOwner.asExpr,
      status.asExpr,
      grounds.asExpr,
      violation.asExpr,
      reason.asExpr,
    ],
  );

  /// Insert row into the `moderationCases` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `reporterEmail`, `openedAt`, `resolvedAt`, `source`, `kind`, `subject`, `url`, `appealedCaseId`, `isSubjectOwner`, `status`, `grounds`, `violation`, `reason`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ModerationCaseRow> upsertValue({
    required String caseId,
    required String reporterEmail,
    required DateTime openedAt,
    DateTime? resolvedAt,
    required String source,
    required String kind,
    required String subject,
    String? url,
    String? appealedCaseId,
    required bool isSubjectOwner,
    required String status,
    String? grounds,
    String? violation,
    String? reason,
  }) =>
      insertValue(
            caseId: caseId,
            reporterEmail: reporterEmail,
            openedAt: openedAt,
            resolvedAt: resolvedAt,
            source: source,
            kind: kind,
            subject: subject,
            url: url,
            appealedCaseId: appealedCaseId,
            isSubjectOwner: isSubjectOwner,
            status: status,
            grounds: grounds,
            violation: violation,
            reason: reason,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              reporterEmail: excluded.reporterEmail,
              openedAt: excluded.openedAt,
              resolvedAt: excluded.resolvedAt,
              source: excluded.source,
              kind: excluded.kind,
              subject: excluded.subject,
              url: excluded.url,
              appealedCaseId: excluded.appealedCaseId,
              isSubjectOwner: excluded.isSubjectOwner,
              status: excluded.status,
              grounds: excluded.grounds,
              violation: excluded.violation,
              reason: excluded.reason,
            ),
          );

  /// Bulk insert rows into the `moderationCases` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<ModerationCaseRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) caseId,
    required String Function(T row) reporterEmail,
    required DateTime Function(T row) openedAt,
    DateTime? Function(T row)? resolvedAt,
    required String Function(T row) source,
    required String Function(T row) kind,
    required String Function(T row) subject,
    String? Function(T row)? url,
    String? Function(T row)? appealedCaseId,
    required bool Function(T row) isSubjectOwner,
    required String Function(T row) status,
    String? Function(T row)? grounds,
    String? Function(T row)? violation,
    String? Function(T row)? reason,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      caseId,
      reporterEmail,
      openedAt,
      resolvedAt,
      source,
      kind,
      subject,
      url,
      appealedCaseId,
      isSubjectOwner,
      status,
      grounds,
      violation,
      reason,
    ],
  );

  /// Delete a single row from the `moderationCases` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<ModerationCaseRow> delete(String caseId) => $ForGeneratedCode
      .deleteSingle(byKey(caseId), _$ModerationCaseRow._$table);
}

/// Extension methods for building queries against the `moderationCases` table.
extension QueryModerationCaseRowExt on Query<(Expr<ModerationCaseRow>,)> {
  /// Lookup a single row in `moderationCases` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<ModerationCaseRow>,)> byKey(String caseId) => where(
    (moderationCaseRow) => moderationCaseRow.caseId.equalsValue(caseId),
  ).first;

  /// Update all rows in the `moderationCases` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<ModerationCaseRow> update(
    UpdateSet<ModerationCaseRow> Function(
      Expr<ModerationCaseRow> moderationCaseRow,
      UpdateSet<ModerationCaseRow> Function({
        Expr<String> caseId,
        Expr<String> reporterEmail,
        Expr<DateTime> openedAt,
        Expr<DateTime?> resolvedAt,
        Expr<String> source,
        Expr<String> kind,
        Expr<String> subject,
        Expr<String?> url,
        Expr<String?> appealedCaseId,
        Expr<bool> isSubjectOwner,
        Expr<String> status,
        Expr<String?> grounds,
        Expr<String?> violation,
        Expr<String?> reason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<ModerationCaseRow>(
    this,
    _$ModerationCaseRow._$table,
    (moderationCaseRow) => updateBuilder(
      moderationCaseRow,
      ({
        Expr<String>? caseId,
        Expr<String>? reporterEmail,
        Expr<DateTime>? openedAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String>? source,
        Expr<String>? kind,
        Expr<String>? subject,
        Expr<String?>? url,
        Expr<String?>? appealedCaseId,
        Expr<bool>? isSubjectOwner,
        Expr<String>? status,
        Expr<String?>? grounds,
        Expr<String?>? violation,
        Expr<String?>? reason,
      }) => $ForGeneratedCode.buildUpdate<ModerationCaseRow>([
        caseId,
        reporterEmail,
        openedAt,
        resolvedAt,
        source,
        kind,
        subject,
        url,
        appealedCaseId,
        isSubjectOwner,
        status,
        grounds,
        violation,
        reason,
      ]),
    ),
  );

  /// Delete all rows in the `moderationCases` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<ModerationCaseRow> delete() =>
      $ForGeneratedCode.delete(this, _$ModerationCaseRow._$table);
}

/// Extension methods for building point queries against the `moderationCases` table.
extension QuerySingleModerationCaseRowExt
    on QuerySingle<(Expr<ModerationCaseRow>,)> {
  /// Update the row (if any) in the `moderationCases` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<ModerationCaseRow> update(
    UpdateSet<ModerationCaseRow> Function(
      Expr<ModerationCaseRow> moderationCaseRow,
      UpdateSet<ModerationCaseRow> Function({
        Expr<String> caseId,
        Expr<String> reporterEmail,
        Expr<DateTime> openedAt,
        Expr<DateTime?> resolvedAt,
        Expr<String> source,
        Expr<String> kind,
        Expr<String> subject,
        Expr<String?> url,
        Expr<String?> appealedCaseId,
        Expr<bool> isSubjectOwner,
        Expr<String> status,
        Expr<String?> grounds,
        Expr<String?> violation,
        Expr<String?> reason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<ModerationCaseRow>(
    this,
    _$ModerationCaseRow._$table,
    (moderationCaseRow) => updateBuilder(
      moderationCaseRow,
      ({
        Expr<String>? caseId,
        Expr<String>? reporterEmail,
        Expr<DateTime>? openedAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String>? source,
        Expr<String>? kind,
        Expr<String>? subject,
        Expr<String?>? url,
        Expr<String?>? appealedCaseId,
        Expr<bool>? isSubjectOwner,
        Expr<String>? status,
        Expr<String?>? grounds,
        Expr<String?>? violation,
        Expr<String?>? reason,
      }) => $ForGeneratedCode.buildUpdate<ModerationCaseRow>([
        caseId,
        reporterEmail,
        openedAt,
        resolvedAt,
        source,
        kind,
        subject,
        url,
        appealedCaseId,
        isSubjectOwner,
        status,
        grounds,
        violation,
        reason,
      ]),
    ),
  );

  /// Delete the row (if any) in the `moderationCases` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<ModerationCaseRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$ModerationCaseRow._$table);
}

/// Extension methods for expressions on a row in the `moderationCases` table.
extension ExpressionModerationCaseRowExt on Expr<ModerationCaseRow> {
  /// Matches `ModerationCase.caseId`.
  Expr<String> get caseId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The email of the reporter.
  Expr<String> get reporterEmail =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The case was opened at this time.
  Expr<DateTime> get openedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The case was resolved at this time (or `null` if it is still open).
  Expr<DateTime?> get resolvedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// One of the `ModerationSource` values.
  Expr<String> get source =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// One of the `ModerationKind` values.
  Expr<String> get kind =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// The fully qualified name of the subject (e.g. `package:<package>`).
  ///
  /// This is not a foreign key: the subject may be a user email, or an entity
  /// that has been deleted.
  Expr<String> get subject =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The URL of the page from where the reporter navigated to the report page.
  Expr<String?> get url =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// The `caseId` of the appealed case (or `null`).
  Expr<String?> get appealedCaseId =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  /// Whether the reporter is a known owner of the [subject].
  Expr<bool> get isSubjectOwner =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.boolean);

  /// One of the `ModerationStatus` values.
  Expr<String> get status =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// One of the `ModerationGrounds` values (or `null` while pending).
  Expr<String?> get grounds =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.text);

  /// One of the `ModerationViolation` values (or `null` while pending).
  Expr<String?> get violation =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.text);

  /// The text from the statement of reasons sent to the user.
  Expr<String?> get reason =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.text);

  /// Get [SubQuery] of rows from the `moderationActionLogs` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [ModerationActionLog] rows,
  /// where [ModerationActionLog.caseId]
  /// references [ModerationCaseRow.caseId]
  /// in this row.
  SubQuery<(Expr<ModerationActionLog>,)> get actionLogs => $ForGeneratedCode
      .subqueryTable(_$ModerationActionLog._$table)
      .where((r) => r.caseId.equalsUnlessNull(caseId));
}

extension ExpressionNullableModerationCaseRowExt on Expr<ModerationCaseRow?> {
  /// Matches `ModerationCase.caseId`.
  Expr<String?> get caseId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The email of the reporter.
  Expr<String?> get reporterEmail =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The case was opened at this time.
  Expr<DateTime?> get openedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The case was resolved at this time (or `null` if it is still open).
  Expr<DateTime?> get resolvedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// One of the `ModerationSource` values.
  Expr<String?> get source =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// One of the `ModerationKind` values.
  Expr<String?> get kind =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// The fully qualified name of the subject (e.g. `package:<package>`).
  ///
  /// This is not a foreign key: the subject may be a user email, or an entity
  /// that has been deleted.
  Expr<String?> get subject =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The URL of the page from where the reporter navigated to the report page.
  Expr<String?> get url =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// The `caseId` of the appealed case (or `null`).
  Expr<String?> get appealedCaseId =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  /// Whether the reporter is a known owner of the [subject].
  Expr<bool?> get isSubjectOwner =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.boolean);

  /// One of the `ModerationStatus` values.
  Expr<String?> get status =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// One of the `ModerationGrounds` values (or `null` while pending).
  Expr<String?> get grounds =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.text);

  /// One of the `ModerationViolation` values (or `null` while pending).
  Expr<String?> get violation =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.text);

  /// The text from the statement of reasons sent to the user.
  Expr<String?> get reason =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.text);

  /// Get [SubQuery] of rows from the `moderationActionLogs` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [ModerationActionLog] rows,
  /// where [ModerationActionLog.caseId]
  /// references [ModerationCaseRow.caseId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<ModerationActionLog>,)> get actionLogs => $ForGeneratedCode
      .subqueryTable(_$ModerationActionLog._$table)
      .where((r) => r.caseId.equalsUnlessNull(caseId));

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => caseId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinModerationCaseRowModerationActionLogExt
    on InnerJoin<(Expr<ModerationCaseRow>,), (Expr<ModerationActionLog>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationCaseRow.caseId] = [ModerationActionLog.caseId].
  Query<(Expr<ModerationCaseRow>, Expr<ModerationActionLog>)> usingParent() =>
      on((a, b) => a.caseId.equalsUnlessNull(b.caseId));
}

extension LeftJoinModerationCaseRowModerationActionLogExt
    on LeftJoin<(Expr<ModerationCaseRow>,), (Expr<ModerationActionLog>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationCaseRow.caseId] = [ModerationActionLog.caseId].
  Query<(Expr<ModerationCaseRow>, Expr<ModerationActionLog?>)> usingParent() =>
      on((a, b) => a.caseId.equalsUnlessNull(b.caseId));
}

extension RightJoinModerationCaseRowModerationActionLogExt
    on RightJoin<(Expr<ModerationCaseRow>,), (Expr<ModerationActionLog>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationCaseRow.caseId] = [ModerationActionLog.caseId].
  Query<(Expr<ModerationCaseRow?>, Expr<ModerationActionLog>)> usingParent() =>
      on((a, b) => a.caseId.equalsUnlessNull(b.caseId));
}

/// `Table<ModerationCaseRow>` conflict targets for use with `.onConflict`.
enum ModerationCaseRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `caseId`.
  primaryKey(['case_id']);

  const ModerationCaseRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertModerationCaseRowExt on Insert<ModerationCaseRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((moderationCaseRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<ModerationCaseRow> onConflict(
    ModerationCaseRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictModerationCaseRowExt
    on InsertOnConflict<ModerationCaseRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `moderationCaseRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<ModerationCaseRow> update(
    UpdateSet<ModerationCaseRow> Function(
      Expr<ModerationCaseRow> moderationCaseRow,
      Expr<ModerationCaseRow> excluded,
      UpdateSet<ModerationCaseRow> Function({
        Expr<String> caseId,
        Expr<String> reporterEmail,
        Expr<DateTime> openedAt,
        Expr<DateTime?> resolvedAt,
        Expr<String> source,
        Expr<String> kind,
        Expr<String> subject,
        Expr<String?> url,
        Expr<String?> appealedCaseId,
        Expr<bool> isSubjectOwner,
        Expr<String> status,
        Expr<String?> grounds,
        Expr<String?> violation,
        Expr<String?> reason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<ModerationCaseRow>(
    this,
    (moderationCaseRow, excluded) => updateBuilder(
      moderationCaseRow,
      excluded,
      ({
        Expr<String>? caseId,
        Expr<String>? reporterEmail,
        Expr<DateTime>? openedAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String>? source,
        Expr<String>? kind,
        Expr<String>? subject,
        Expr<String?>? url,
        Expr<String?>? appealedCaseId,
        Expr<bool>? isSubjectOwner,
        Expr<String>? status,
        Expr<String?>? grounds,
        Expr<String?>? violation,
        Expr<String?>? reason,
      }) => $ForGeneratedCode.buildUpdate<ModerationCaseRow>([
        caseId,
        reporterEmail,
        openedAt,
        resolvedAt,
        source,
        kind,
        subject,
        url,
        appealedCaseId,
        isSubjectOwner,
        status,
        grounds,
        violation,
        reason,
      ]),
    ),
  );
}

extension InsertSingleModerationCaseRowExt on InsertSingle<ModerationCaseRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((moderationCaseRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<ModerationCaseRow> onConflict(
    ModerationCaseRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleModerationCaseRowExt
    on InsertOnConflictSingle<ModerationCaseRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `moderationCaseRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<ModerationCaseRow> update(
    UpdateSet<ModerationCaseRow> Function(
      Expr<ModerationCaseRow> moderationCaseRow,
      Expr<ModerationCaseRow> excluded,
      UpdateSet<ModerationCaseRow> Function({
        Expr<String> caseId,
        Expr<String> reporterEmail,
        Expr<DateTime> openedAt,
        Expr<DateTime?> resolvedAt,
        Expr<String> source,
        Expr<String> kind,
        Expr<String> subject,
        Expr<String?> url,
        Expr<String?> appealedCaseId,
        Expr<bool> isSubjectOwner,
        Expr<String> status,
        Expr<String?> grounds,
        Expr<String?> violation,
        Expr<String?> reason,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<ModerationCaseRow>(
    this,
    (moderationCaseRow, excluded) => updateBuilder(
      moderationCaseRow,
      excluded,
      ({
        Expr<String>? caseId,
        Expr<String>? reporterEmail,
        Expr<DateTime>? openedAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String>? source,
        Expr<String>? kind,
        Expr<String>? subject,
        Expr<String?>? url,
        Expr<String?>? appealedCaseId,
        Expr<bool>? isSubjectOwner,
        Expr<String>? status,
        Expr<String?>? grounds,
        Expr<String?>? violation,
        Expr<String?>? reason,
      }) => $ForGeneratedCode.buildUpdate<ModerationCaseRow>([
        caseId,
        reporterEmail,
        openedAt,
        resolvedAt,
        source,
        kind,
        subject,
        url,
        appealedCaseId,
        isSubjectOwner,
        status,
        grounds,
        violation,
        reason,
      ]),
    ),
  );
}

final class _$ModerationActionLog extends ModerationActionLog {
  _$ModerationActionLog._(
    this.caseId,
    this.logId,
    this.createdAt,
    this.subject,
    this.action,
    this.note,
  );

  @override
  final String caseId;

  @override
  final String logId;

  @override
  final DateTime createdAt;

  @override
  final String subject;

  @override
  final String action;

  @override
  final String? note;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'moderation_action_logs',
    columns: <String>[
      'case_id',
      'log_id',
      'created_at',
      'subject',
      'action',
      'note',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['case_id', 'log_id'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'parent',
        columns: ['case_id'],
        referencedTable: 'moderation_cases',
        referencedColumns: ['case_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [],
    readRow: _$ModerationActionLog._$fromDatabase,
  );

  static ModerationActionLog? _$fromDatabase(RowReader row) {
    final caseId = row.readString();
    final logId = row.readString();
    final createdAt = row.readDateTime();
    final subject = row.readString();
    final action = row.readString();
    final note = row.readString();
    if (caseId == null &&
        logId == null &&
        createdAt == null &&
        subject == null &&
        action == null &&
        note == null) {
      return null;
    }
    return _$ModerationActionLog._(
      caseId!,
      logId!,
      createdAt!,
      subject!,
      action!,
      note,
    );
  }

  @override
  String toString() =>
      'ModerationActionLog(caseId: "$caseId", logId: "$logId", createdAt: "$createdAt", subject: "$subject", action: "$action", note: "$note")';
}

/// Extension methods for table defined in [ModerationActionLog].
extension TableModerationActionLogExt on Table<ModerationActionLog> {
  /// Insert row into the `moderationActionLogs` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ModerationActionLog> insert({
    required Expr<String> caseId,
    required Expr<String> logId,
    required Expr<DateTime> createdAt,
    required Expr<String> subject,
    required Expr<String> action,
    Expr<String?>? note,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [caseId, logId, createdAt, subject, action, note],
  );

  /// Insert row into the `moderationActionLogs` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `subject`, `action`, `note`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ModerationActionLog> upsert({
    required Expr<String> caseId,
    required Expr<String> logId,
    required Expr<DateTime> createdAt,
    required Expr<String> subject,
    required Expr<String> action,
    Expr<String?>? note,
  }) =>
      insert(
            caseId: caseId,
            logId: logId,
            createdAt: createdAt,
            subject: subject,
            action: action,
            note: note,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              subject: excluded.subject,
              action: excluded.action,
              note: excluded.note,
            ),
          );

  /// Insert row into the `moderationActionLogs` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ModerationActionLog> insertValue({
    required String caseId,
    required String logId,
    required DateTime createdAt,
    required String subject,
    required String action,
    String? note,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      caseId.asExpr,
      logId.asExpr,
      createdAt.asExpr,
      subject.asExpr,
      action.asExpr,
      note.asExpr,
    ],
  );

  /// Insert row into the `moderationActionLogs` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `subject`, `action`, `note`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ModerationActionLog> upsertValue({
    required String caseId,
    required String logId,
    required DateTime createdAt,
    required String subject,
    required String action,
    String? note,
  }) =>
      insertValue(
            caseId: caseId,
            logId: logId,
            createdAt: createdAt,
            subject: subject,
            action: action,
            note: note,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              subject: excluded.subject,
              action: excluded.action,
              note: excluded.note,
            ),
          );

  /// Bulk insert rows into the `moderationActionLogs` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<ModerationActionLog> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) caseId,
    required String Function(T row) logId,
    required DateTime Function(T row) createdAt,
    required String Function(T row) subject,
    required String Function(T row) action,
    String? Function(T row)? note,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [caseId, logId, createdAt, subject, action, note],
  );

  /// Delete a single row from the `moderationActionLogs` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<ModerationActionLog> delete(String caseId, String logId) =>
      $ForGeneratedCode.deleteSingle(
        byKey(caseId, logId),
        _$ModerationActionLog._$table,
      );
}

/// Extension methods for building queries against the `moderationActionLogs` table.
extension QueryModerationActionLogExt on Query<(Expr<ModerationActionLog>,)> {
  /// Lookup a single row in `moderationActionLogs` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<ModerationActionLog>,)> byKey(
    String caseId,
    String logId,
  ) => where(
    (moderationActionLog) =>
        moderationActionLog.caseId.equalsValue(caseId) &
        moderationActionLog.logId.equalsValue(logId),
  ).first;

  /// Update all rows in the `moderationActionLogs` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<ModerationActionLog> update(
    UpdateSet<ModerationActionLog> Function(
      Expr<ModerationActionLog> moderationActionLog,
      UpdateSet<ModerationActionLog> Function({
        Expr<String> caseId,
        Expr<String> logId,
        Expr<DateTime> createdAt,
        Expr<String> subject,
        Expr<String> action,
        Expr<String?> note,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<ModerationActionLog>(
    this,
    _$ModerationActionLog._$table,
    (moderationActionLog) => updateBuilder(
      moderationActionLog,
      ({
        Expr<String>? caseId,
        Expr<String>? logId,
        Expr<DateTime>? createdAt,
        Expr<String>? subject,
        Expr<String>? action,
        Expr<String?>? note,
      }) => $ForGeneratedCode.buildUpdate<ModerationActionLog>([
        caseId,
        logId,
        createdAt,
        subject,
        action,
        note,
      ]),
    ),
  );

  /// Delete all rows in the `moderationActionLogs` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<ModerationActionLog> delete() =>
      $ForGeneratedCode.delete(this, _$ModerationActionLog._$table);
}

/// Extension methods for building point queries against the `moderationActionLogs` table.
extension QuerySingleModerationActionLogExt
    on QuerySingle<(Expr<ModerationActionLog>,)> {
  /// Update the row (if any) in the `moderationActionLogs` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<ModerationActionLog> update(
    UpdateSet<ModerationActionLog> Function(
      Expr<ModerationActionLog> moderationActionLog,
      UpdateSet<ModerationActionLog> Function({
        Expr<String> caseId,
        Expr<String> logId,
        Expr<DateTime> createdAt,
        Expr<String> subject,
        Expr<String> action,
        Expr<String?> note,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<ModerationActionLog>(
    this,
    _$ModerationActionLog._$table,
    (moderationActionLog) => updateBuilder(
      moderationActionLog,
      ({
        Expr<String>? caseId,
        Expr<String>? logId,
        Expr<DateTime>? createdAt,
        Expr<String>? subject,
        Expr<String>? action,
        Expr<String?>? note,
      }) => $ForGeneratedCode.buildUpdate<ModerationActionLog>([
        caseId,
        logId,
        createdAt,
        subject,
        action,
        note,
      ]),
    ),
  );

  /// Delete the row (if any) in the `moderationActionLogs` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<ModerationActionLog> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$ModerationActionLog._$table);
}

/// Extension methods for expressions on a row in the `moderationActionLogs` table.
extension ExpressionModerationActionLogExt on Expr<ModerationActionLog> {
  Expr<String> get caseId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// A ULID (in UUID format) generated from [createdAt], so ordering by it
  /// matches the order of the entries.
  Expr<String> get logId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The timestamp of the action.
  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The fully qualified name of the subject the action was applied to.
  Expr<String> get subject =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// One of the `ModerationAction` enum names (`apply` or `revert`).
  Expr<String> get action =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String?> get note =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `moderationCases` referenced in
  /// [caseId].
  ///
  /// The gets the row from table `moderationCases` where
  /// [ModerationCaseRow.caseId]
  /// is equal to [caseId].
  Expr<ModerationCaseRow> get parent => $ForGeneratedCode
      .subqueryTable(_$ModerationCaseRow._$table)
      .where((r) => r.caseId.equalsUnlessNull(caseId))
      .first
      .asNotNull();
}

extension ExpressionNullableModerationActionLogExt
    on Expr<ModerationActionLog?> {
  Expr<String?> get caseId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// A ULID (in UUID format) generated from [createdAt], so ordering by it
  /// matches the order of the entries.
  Expr<String?> get logId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The timestamp of the action.
  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The fully qualified name of the subject the action was applied to.
  Expr<String?> get subject =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// One of the `ModerationAction` enum names (`apply` or `revert`).
  Expr<String?> get action =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String?> get note =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `moderationCases` referenced in
  /// [caseId].
  ///
  /// The gets the row from table `moderationCases` where
  /// [ModerationCaseRow.caseId]
  /// is equal to [caseId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<ModerationCaseRow?> get parent => $ForGeneratedCode
      .subqueryTable(_$ModerationCaseRow._$table)
      .where((r) => r.caseId.equalsUnlessNull(caseId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => caseId.isNotNull() & logId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinModerationActionLogModerationCaseRowExt
    on InnerJoin<(Expr<ModerationActionLog>,), (Expr<ModerationCaseRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationActionLog.caseId] = [ModerationCaseRow.caseId].
  Query<(Expr<ModerationActionLog>, Expr<ModerationCaseRow>)> usingParent() =>
      on((a, b) => b.caseId.equalsUnlessNull(a.caseId));
}

extension LeftJoinModerationActionLogModerationCaseRowExt
    on LeftJoin<(Expr<ModerationActionLog>,), (Expr<ModerationCaseRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationActionLog.caseId] = [ModerationCaseRow.caseId].
  Query<(Expr<ModerationActionLog>, Expr<ModerationCaseRow?>)> usingParent() =>
      on((a, b) => b.caseId.equalsUnlessNull(a.caseId));
}

extension RightJoinModerationActionLogModerationCaseRowExt
    on RightJoin<(Expr<ModerationActionLog>,), (Expr<ModerationCaseRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [ModerationActionLog.caseId] = [ModerationCaseRow.caseId].
  Query<(Expr<ModerationActionLog?>, Expr<ModerationCaseRow>)> usingParent() =>
      on((a, b) => b.caseId.equalsUnlessNull(a.caseId));
}

/// `Table<ModerationActionLog>` conflict targets for use with `.onConflict`.
enum ModerationActionLogConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `caseId`, `logId`.
  primaryKey(['case_id', 'log_id']);

  const ModerationActionLogConflict(this._fields);

  final List<String> _fields;
}

extension InsertModerationActionLogExt on Insert<ModerationActionLog> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((moderationActionLog, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<ModerationActionLog> onConflict(
    ModerationActionLogConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictModerationActionLogExt
    on InsertOnConflict<ModerationActionLog> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `moderationActionLog` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<ModerationActionLog> update(
    UpdateSet<ModerationActionLog> Function(
      Expr<ModerationActionLog> moderationActionLog,
      Expr<ModerationActionLog> excluded,
      UpdateSet<ModerationActionLog> Function({
        Expr<String> caseId,
        Expr<String> logId,
        Expr<DateTime> createdAt,
        Expr<String> subject,
        Expr<String> action,
        Expr<String?> note,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<ModerationActionLog>(
    this,
    (moderationActionLog, excluded) => updateBuilder(
      moderationActionLog,
      excluded,
      ({
        Expr<String>? caseId,
        Expr<String>? logId,
        Expr<DateTime>? createdAt,
        Expr<String>? subject,
        Expr<String>? action,
        Expr<String?>? note,
      }) => $ForGeneratedCode.buildUpdate<ModerationActionLog>([
        caseId,
        logId,
        createdAt,
        subject,
        action,
        note,
      ]),
    ),
  );
}

extension InsertSingleModerationActionLogExt
    on InsertSingle<ModerationActionLog> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((moderationActionLog, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<ModerationActionLog> onConflict(
    ModerationActionLogConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleModerationActionLogExt
    on InsertOnConflictSingle<ModerationActionLog> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `moderationActionLog` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<ModerationActionLog> update(
    UpdateSet<ModerationActionLog> Function(
      Expr<ModerationActionLog> moderationActionLog,
      Expr<ModerationActionLog> excluded,
      UpdateSet<ModerationActionLog> Function({
        Expr<String> caseId,
        Expr<String> logId,
        Expr<DateTime> createdAt,
        Expr<String> subject,
        Expr<String> action,
        Expr<String?> note,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<ModerationActionLog>(
    this,
    (moderationActionLog, excluded) => updateBuilder(
      moderationActionLog,
      excluded,
      ({
        Expr<String>? caseId,
        Expr<String>? logId,
        Expr<DateTime>? createdAt,
        Expr<String>? subject,
        Expr<String>? action,
        Expr<String?>? note,
      }) => $ForGeneratedCode.buildUpdate<ModerationActionLog>([
        caseId,
        logId,
        createdAt,
        subject,
        action,
        note,
      ]),
    ),
  );
}

final class _$NeatTaskStatus extends NeatTaskStatus {
  _$NeatTaskStatus._(
    this.taskName,
    this.runtimeVersion,
    this.status,
    this.etag,
    this.updatedAt,
  );

  @override
  final String taskName;

  @override
  final String runtimeVersion;

  @override
  final Uint8List status;

  @override
  final String etag;

  @override
  final DateTime updatedAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'neat_task_statuses',
    columns: <String>[
      'task_name',
      'runtime_version',
      'status',
      'etag',
      'updated_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.blob,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['task_name', 'runtime_version'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['updated_at'],
      ),
    ],
    readRow: _$NeatTaskStatus._$fromDatabase,
  );

  static NeatTaskStatus? _$fromDatabase(RowReader row) {
    final taskName = row.readString();
    final runtimeVersion = row.readString();
    final status = row.readUint8List();
    final etag = row.readString();
    final updatedAt = row.readDateTime();
    if (taskName == null &&
        runtimeVersion == null &&
        status == null &&
        etag == null &&
        updatedAt == null) {
      return null;
    }
    return _$NeatTaskStatus._(
      taskName!,
      runtimeVersion!,
      status!,
      etag!,
      updatedAt!,
    );
  }

  @override
  String toString() =>
      'NeatTaskStatus(taskName: "$taskName", runtimeVersion: "$runtimeVersion", status: "$status", etag: "$etag", updatedAt: "$updatedAt")';
}

/// Extension methods for table defined in [NeatTaskStatus].
extension TableNeatTaskStatusExt on Table<NeatTaskStatus> {
  /// Insert row into the `neatTaskStatuses` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<NeatTaskStatus> insert({
    required Expr<String> taskName,
    required Expr<String> runtimeVersion,
    required Expr<Uint8List> status,
    required Expr<String> etag,
    required Expr<DateTime> updatedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [taskName, runtimeVersion, status, etag, updatedAt],
  );

  /// Insert row into the `neatTaskStatuses` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `status`, `etag`, `updatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<NeatTaskStatus> upsert({
    required Expr<String> taskName,
    required Expr<String> runtimeVersion,
    required Expr<Uint8List> status,
    required Expr<String> etag,
    required Expr<DateTime> updatedAt,
  }) =>
      insert(
            taskName: taskName,
            runtimeVersion: runtimeVersion,
            status: status,
            etag: etag,
            updatedAt: updatedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              status: excluded.status,
              etag: excluded.etag,
              updatedAt: excluded.updatedAt,
            ),
          );

  /// Insert row into the `neatTaskStatuses` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<NeatTaskStatus> insertValue({
    required String taskName,
    required String runtimeVersion,
    required Uint8List status,
    required String etag,
    required DateTime updatedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      taskName.asExpr,
      runtimeVersion.asExpr,
      status.asExpr,
      etag.asExpr,
      updatedAt.asExpr,
    ],
  );

  /// Insert row into the `neatTaskStatuses` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `status`, `etag`, `updatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<NeatTaskStatus> upsertValue({
    required String taskName,
    required String runtimeVersion,
    required Uint8List status,
    required String etag,
    required DateTime updatedAt,
  }) =>
      insertValue(
            taskName: taskName,
            runtimeVersion: runtimeVersion,
            status: status,
            etag: etag,
            updatedAt: updatedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              status: excluded.status,
              etag: excluded.etag,
              updatedAt: excluded.updatedAt,
            ),
          );

  /// Bulk insert rows into the `neatTaskStatuses` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<NeatTaskStatus> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) taskName,
    required String Function(T row) runtimeVersion,
    required Uint8List Function(T row) status,
    required String Function(T row) etag,
    required DateTime Function(T row) updatedAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [taskName, runtimeVersion, status, etag, updatedAt],
  );

  /// Delete a single row from the `neatTaskStatuses` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<NeatTaskStatus> delete(String taskName, String runtimeVersion) =>
      $ForGeneratedCode.deleteSingle(
        byKey(taskName, runtimeVersion),
        _$NeatTaskStatus._$table,
      );
}

/// Extension methods for building queries against the `neatTaskStatuses` table.
extension QueryNeatTaskStatusExt on Query<(Expr<NeatTaskStatus>,)> {
  /// Lookup a single row in `neatTaskStatuses` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<NeatTaskStatus>,)> byKey(
    String taskName,
    String runtimeVersion,
  ) => where(
    (neatTaskStatus) =>
        neatTaskStatus.taskName.equalsValue(taskName) &
        neatTaskStatus.runtimeVersion.equalsValue(runtimeVersion),
  ).first;

  /// Update all rows in the `neatTaskStatuses` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<NeatTaskStatus> update(
    UpdateSet<NeatTaskStatus> Function(
      Expr<NeatTaskStatus> neatTaskStatus,
      UpdateSet<NeatTaskStatus> Function({
        Expr<String> taskName,
        Expr<String> runtimeVersion,
        Expr<Uint8List> status,
        Expr<String> etag,
        Expr<DateTime> updatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<NeatTaskStatus>(
    this,
    _$NeatTaskStatus._$table,
    (neatTaskStatus) => updateBuilder(
      neatTaskStatus,
      ({
        Expr<String>? taskName,
        Expr<String>? runtimeVersion,
        Expr<Uint8List>? status,
        Expr<String>? etag,
        Expr<DateTime>? updatedAt,
      }) => $ForGeneratedCode.buildUpdate<NeatTaskStatus>([
        taskName,
        runtimeVersion,
        status,
        etag,
        updatedAt,
      ]),
    ),
  );

  /// Delete all rows in the `neatTaskStatuses` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<NeatTaskStatus> delete() =>
      $ForGeneratedCode.delete(this, _$NeatTaskStatus._$table);
}

/// Extension methods for building point queries against the `neatTaskStatuses` table.
extension QuerySingleNeatTaskStatusExt on QuerySingle<(Expr<NeatTaskStatus>,)> {
  /// Update the row (if any) in the `neatTaskStatuses` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<NeatTaskStatus> update(
    UpdateSet<NeatTaskStatus> Function(
      Expr<NeatTaskStatus> neatTaskStatus,
      UpdateSet<NeatTaskStatus> Function({
        Expr<String> taskName,
        Expr<String> runtimeVersion,
        Expr<Uint8List> status,
        Expr<String> etag,
        Expr<DateTime> updatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<NeatTaskStatus>(
    this,
    _$NeatTaskStatus._$table,
    (neatTaskStatus) => updateBuilder(
      neatTaskStatus,
      ({
        Expr<String>? taskName,
        Expr<String>? runtimeVersion,
        Expr<Uint8List>? status,
        Expr<String>? etag,
        Expr<DateTime>? updatedAt,
      }) => $ForGeneratedCode.buildUpdate<NeatTaskStatus>([
        taskName,
        runtimeVersion,
        status,
        etag,
        updatedAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `neatTaskStatuses` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<NeatTaskStatus> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$NeatTaskStatus._$table);
}

/// Extension methods for expressions on a row in the `neatTaskStatuses` table.
extension ExpressionNeatTaskStatusExt on Expr<NeatTaskStatus> {
  /// The name of the task.
  Expr<String> get taskName =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The `runtimeVersion` this status is scoped to, or `-` for tasks that
  /// are not scoped to a specific runtime version.
  Expr<String> get runtimeVersion =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The serialized `neat_periodic_task` status payload.
  Expr<Uint8List> get status =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.blob);

  /// The etag of the entity, generated whenever the status is claimed.
  Expr<String> get etag =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The time this row was last updated.
  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);
}

extension ExpressionNullableNeatTaskStatusExt on Expr<NeatTaskStatus?> {
  /// The name of the task.
  Expr<String?> get taskName =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The `runtimeVersion` this status is scoped to, or `-` for tasks that
  /// are not scoped to a specific runtime version.
  Expr<String?> get runtimeVersion =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The serialized `neat_periodic_task` status payload.
  Expr<Uint8List?> get status =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.blob);

  /// The etag of the entity, generated whenever the status is claimed.
  Expr<String?> get etag =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  /// The time this row was last updated.
  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => taskName.isNotNull() & runtimeVersion.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<NeatTaskStatus>` conflict targets for use with `.onConflict`.
enum NeatTaskStatusConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `taskName`, `runtimeVersion`.
  primaryKey(['task_name', 'runtime_version']);

  const NeatTaskStatusConflict(this._fields);

  final List<String> _fields;
}

extension InsertNeatTaskStatusExt on Insert<NeatTaskStatus> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((neatTaskStatus, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<NeatTaskStatus> onConflict(NeatTaskStatusConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictNeatTaskStatusExt
    on InsertOnConflict<NeatTaskStatus> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `neatTaskStatus` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<NeatTaskStatus> update(
    UpdateSet<NeatTaskStatus> Function(
      Expr<NeatTaskStatus> neatTaskStatus,
      Expr<NeatTaskStatus> excluded,
      UpdateSet<NeatTaskStatus> Function({
        Expr<String> taskName,
        Expr<String> runtimeVersion,
        Expr<Uint8List> status,
        Expr<String> etag,
        Expr<DateTime> updatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<NeatTaskStatus>(
    this,
    (neatTaskStatus, excluded) => updateBuilder(
      neatTaskStatus,
      excluded,
      ({
        Expr<String>? taskName,
        Expr<String>? runtimeVersion,
        Expr<Uint8List>? status,
        Expr<String>? etag,
        Expr<DateTime>? updatedAt,
      }) => $ForGeneratedCode.buildUpdate<NeatTaskStatus>([
        taskName,
        runtimeVersion,
        status,
        etag,
        updatedAt,
      ]),
    ),
  );
}

extension InsertSingleNeatTaskStatusExt on InsertSingle<NeatTaskStatus> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((neatTaskStatus, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<NeatTaskStatus> onConflict(
    NeatTaskStatusConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleNeatTaskStatusExt
    on InsertOnConflictSingle<NeatTaskStatus> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `neatTaskStatus` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<NeatTaskStatus> update(
    UpdateSet<NeatTaskStatus> Function(
      Expr<NeatTaskStatus> neatTaskStatus,
      Expr<NeatTaskStatus> excluded,
      UpdateSet<NeatTaskStatus> Function({
        Expr<String> taskName,
        Expr<String> runtimeVersion,
        Expr<Uint8List> status,
        Expr<String> etag,
        Expr<DateTime> updatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<NeatTaskStatus>(
    this,
    (neatTaskStatus, excluded) => updateBuilder(
      neatTaskStatus,
      excluded,
      ({
        Expr<String>? taskName,
        Expr<String>? runtimeVersion,
        Expr<Uint8List>? status,
        Expr<String>? etag,
        Expr<DateTime>? updatedAt,
      }) => $ForGeneratedCode.buildUpdate<NeatTaskStatus>([
        taskName,
        runtimeVersion,
        status,
        etag,
        updatedAt,
      ]),
    ),
  );
}

final class _$PackageRow extends PackageRow {
  _$PackageRow._(
    this.name,
    this.createdAt,
    this.updatedAt,
    this.lastVersionPublishedAt,
    this.latestVersion,
    this.latestPublishedAt,
    this.latestPrereleaseVersion,
    this.latestPrereleasePublishedAt,
    this.latestPreviewVersion,
    this.latestPreviewPublishedAt,
    this.publisherId,
    this.versionsCount,
    this.likesCount,
    this.isDiscontinued,
    this.replacedBy,
    this.isUnlisted,
    this.isModerated,
    this.moderatedAt,
    this.isAdminDeleted,
    this.adminDeletedAt,
    this.assignedTagsJson,
    this.deletedVersionsJson,
    this.publishingConfigJson,
    this.latestAdvisoryAt,
  );

  @override
  final String name;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  @override
  final DateTime lastVersionPublishedAt;

  @override
  final String latestVersion;

  @override
  final DateTime? latestPublishedAt;

  @override
  final String? latestPrereleaseVersion;

  @override
  final DateTime? latestPrereleasePublishedAt;

  @override
  final String? latestPreviewVersion;

  @override
  final DateTime? latestPreviewPublishedAt;

  @override
  final String? publisherId;

  @override
  final int versionsCount;

  @override
  final int likesCount;

  @override
  final bool isDiscontinued;

  @override
  final String? replacedBy;

  @override
  final bool isUnlisted;

  @override
  final bool isModerated;

  @override
  final DateTime? moderatedAt;

  @override
  final bool isAdminDeleted;

  @override
  final DateTime? adminDeletedAt;

  @override
  final JsonValue assignedTagsJson;

  @override
  final JsonValue deletedVersionsJson;

  @override
  final JsonValue? publishingConfigJson;

  @override
  final DateTime? latestAdvisoryAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'packages',
    columns: <String>[
      'name',
      'created_at',
      'updated_at',
      'last_version_published_at',
      'latest_version',
      'latest_published_at',
      'latest_prerelease_version',
      'latest_prerelease_published_at',
      'latest_preview_version',
      'latest_preview_published_at',
      'publisher_id',
      'versions_count',
      'likes_count',
      'is_discontinued',
      'replaced_by',
      'is_unlisted',
      'is_moderated',
      'moderated_at',
      'is_admin_deleted',
      'admin_deleted_at',
      'assigned_tags_json',
      'deleted_versions_json',
      'publishing_config_json',
      'latest_advisory_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.integer,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.integer,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['name'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'publisher',
        columns: ['publisher_id'],
        referencedTable: 'publishers',
        referencedColumns: ['publisher_id'],
        onDelete: .setNull,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['created_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['updated_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['last_version_published_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['publisher_id'],
      ),
    ],
    readRow: _$PackageRow._$fromDatabase,
  );

  static PackageRow? _$fromDatabase(RowReader row) {
    final name = row.readString();
    final createdAt = row.readDateTime();
    final updatedAt = row.readDateTime();
    final lastVersionPublishedAt = row.readDateTime();
    final latestVersion = row.readString();
    final latestPublishedAt = row.readDateTime();
    final latestPrereleaseVersion = row.readString();
    final latestPrereleasePublishedAt = row.readDateTime();
    final latestPreviewVersion = row.readString();
    final latestPreviewPublishedAt = row.readDateTime();
    final publisherId = row.readString();
    final versionsCount = row.readInt();
    final likesCount = row.readInt();
    final isDiscontinued = row.readBool();
    final replacedBy = row.readString();
    final isUnlisted = row.readBool();
    final isModerated = row.readBool();
    final moderatedAt = row.readDateTime();
    final isAdminDeleted = row.readBool();
    final adminDeletedAt = row.readDateTime();
    final assignedTagsJson = row.readJsonValue();
    final deletedVersionsJson = row.readJsonValue();
    final publishingConfigJson = row.readJsonValue();
    final latestAdvisoryAt = row.readDateTime();
    if (name == null &&
        createdAt == null &&
        updatedAt == null &&
        lastVersionPublishedAt == null &&
        latestVersion == null &&
        latestPublishedAt == null &&
        latestPrereleaseVersion == null &&
        latestPrereleasePublishedAt == null &&
        latestPreviewVersion == null &&
        latestPreviewPublishedAt == null &&
        publisherId == null &&
        versionsCount == null &&
        likesCount == null &&
        isDiscontinued == null &&
        replacedBy == null &&
        isUnlisted == null &&
        isModerated == null &&
        moderatedAt == null &&
        isAdminDeleted == null &&
        adminDeletedAt == null &&
        assignedTagsJson == null &&
        deletedVersionsJson == null &&
        publishingConfigJson == null &&
        latestAdvisoryAt == null) {
      return null;
    }
    return _$PackageRow._(
      name!,
      createdAt!,
      updatedAt!,
      lastVersionPublishedAt!,
      latestVersion!,
      latestPublishedAt,
      latestPrereleaseVersion,
      latestPrereleasePublishedAt,
      latestPreviewVersion,
      latestPreviewPublishedAt,
      publisherId,
      versionsCount!,
      likesCount!,
      isDiscontinued!,
      replacedBy,
      isUnlisted!,
      isModerated!,
      moderatedAt,
      isAdminDeleted!,
      adminDeletedAt,
      assignedTagsJson!,
      deletedVersionsJson!,
      publishingConfigJson,
      latestAdvisoryAt,
    );
  }

  @override
  String toString() =>
      'PackageRow(name: "$name", createdAt: "$createdAt", updatedAt: "$updatedAt", lastVersionPublishedAt: "$lastVersionPublishedAt", latestVersion: "$latestVersion", latestPublishedAt: "$latestPublishedAt", latestPrereleaseVersion: "$latestPrereleaseVersion", latestPrereleasePublishedAt: "$latestPrereleasePublishedAt", latestPreviewVersion: "$latestPreviewVersion", latestPreviewPublishedAt: "$latestPreviewPublishedAt", publisherId: "$publisherId", versionsCount: "$versionsCount", likesCount: "$likesCount", isDiscontinued: "$isDiscontinued", replacedBy: "$replacedBy", isUnlisted: "$isUnlisted", isModerated: "$isModerated", moderatedAt: "$moderatedAt", isAdminDeleted: "$isAdminDeleted", adminDeletedAt: "$adminDeletedAt", assignedTagsJson: "$assignedTagsJson", deletedVersionsJson: "$deletedVersionsJson", publishingConfigJson: "$publishingConfigJson", latestAdvisoryAt: "$latestAdvisoryAt")';
}

/// Extension methods for table defined in [PackageRow].
extension TablePackageRowExt on Table<PackageRow> {
  /// Insert row into the `packages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageRow> insert({
    required Expr<String> name,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<DateTime> lastVersionPublishedAt,
    required Expr<String> latestVersion,
    Expr<DateTime?>? latestPublishedAt,
    Expr<String?>? latestPrereleaseVersion,
    Expr<DateTime?>? latestPrereleasePublishedAt,
    Expr<String?>? latestPreviewVersion,
    Expr<DateTime?>? latestPreviewPublishedAt,
    Expr<String?>? publisherId,
    required Expr<int> versionsCount,
    required Expr<int> likesCount,
    required Expr<bool> isDiscontinued,
    Expr<String?>? replacedBy,
    required Expr<bool> isUnlisted,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    required Expr<bool> isAdminDeleted,
    Expr<DateTime?>? adminDeletedAt,
    required Expr<JsonValue> assignedTagsJson,
    required Expr<JsonValue> deletedVersionsJson,
    Expr<JsonValue?>? publishingConfigJson,
    Expr<DateTime?>? latestAdvisoryAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      name,
      createdAt,
      updatedAt,
      lastVersionPublishedAt,
      latestVersion,
      latestPublishedAt,
      latestPrereleaseVersion,
      latestPrereleasePublishedAt,
      latestPreviewVersion,
      latestPreviewPublishedAt,
      publisherId,
      versionsCount,
      likesCount,
      isDiscontinued,
      replacedBy,
      isUnlisted,
      isModerated,
      moderatedAt,
      isAdminDeleted,
      adminDeletedAt,
      assignedTagsJson,
      deletedVersionsJson,
      publishingConfigJson,
      latestAdvisoryAt,
    ],
  );

  /// Insert row into the `packages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `updatedAt`, `lastVersionPublishedAt`, `latestVersion`, `latestPublishedAt`, `latestPrereleaseVersion`, `latestPrereleasePublishedAt`, `latestPreviewVersion`, `latestPreviewPublishedAt`, `publisherId`, `versionsCount`, `likesCount`, `isDiscontinued`, `replacedBy`, `isUnlisted`, `isModerated`, `moderatedAt`, `isAdminDeleted`, `adminDeletedAt`, `assignedTagsJson`, `deletedVersionsJson`, `publishingConfigJson`, `latestAdvisoryAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageRow> upsert({
    required Expr<String> name,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<DateTime> lastVersionPublishedAt,
    required Expr<String> latestVersion,
    Expr<DateTime?>? latestPublishedAt,
    Expr<String?>? latestPrereleaseVersion,
    Expr<DateTime?>? latestPrereleasePublishedAt,
    Expr<String?>? latestPreviewVersion,
    Expr<DateTime?>? latestPreviewPublishedAt,
    Expr<String?>? publisherId,
    required Expr<int> versionsCount,
    required Expr<int> likesCount,
    required Expr<bool> isDiscontinued,
    Expr<String?>? replacedBy,
    required Expr<bool> isUnlisted,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    required Expr<bool> isAdminDeleted,
    Expr<DateTime?>? adminDeletedAt,
    required Expr<JsonValue> assignedTagsJson,
    required Expr<JsonValue> deletedVersionsJson,
    Expr<JsonValue?>? publishingConfigJson,
    Expr<DateTime?>? latestAdvisoryAt,
  }) =>
      insert(
            name: name,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastVersionPublishedAt: lastVersionPublishedAt,
            latestVersion: latestVersion,
            latestPublishedAt: latestPublishedAt,
            latestPrereleaseVersion: latestPrereleaseVersion,
            latestPrereleasePublishedAt: latestPrereleasePublishedAt,
            latestPreviewVersion: latestPreviewVersion,
            latestPreviewPublishedAt: latestPreviewPublishedAt,
            publisherId: publisherId,
            versionsCount: versionsCount,
            likesCount: likesCount,
            isDiscontinued: isDiscontinued,
            replacedBy: replacedBy,
            isUnlisted: isUnlisted,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            isAdminDeleted: isAdminDeleted,
            adminDeletedAt: adminDeletedAt,
            assignedTagsJson: assignedTagsJson,
            deletedVersionsJson: deletedVersionsJson,
            publishingConfigJson: publishingConfigJson,
            latestAdvisoryAt: latestAdvisoryAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              lastVersionPublishedAt: excluded.lastVersionPublishedAt,
              latestVersion: excluded.latestVersion,
              latestPublishedAt: excluded.latestPublishedAt,
              latestPrereleaseVersion: excluded.latestPrereleaseVersion,
              latestPrereleasePublishedAt: excluded.latestPrereleasePublishedAt,
              latestPreviewVersion: excluded.latestPreviewVersion,
              latestPreviewPublishedAt: excluded.latestPreviewPublishedAt,
              publisherId: excluded.publisherId,
              versionsCount: excluded.versionsCount,
              likesCount: excluded.likesCount,
              isDiscontinued: excluded.isDiscontinued,
              replacedBy: excluded.replacedBy,
              isUnlisted: excluded.isUnlisted,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              isAdminDeleted: excluded.isAdminDeleted,
              adminDeletedAt: excluded.adminDeletedAt,
              assignedTagsJson: excluded.assignedTagsJson,
              deletedVersionsJson: excluded.deletedVersionsJson,
              publishingConfigJson: excluded.publishingConfigJson,
              latestAdvisoryAt: excluded.latestAdvisoryAt,
            ),
          );

  /// Insert row into the `packages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageRow> insertValue({
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastVersionPublishedAt,
    required String latestVersion,
    DateTime? latestPublishedAt,
    String? latestPrereleaseVersion,
    DateTime? latestPrereleasePublishedAt,
    String? latestPreviewVersion,
    DateTime? latestPreviewPublishedAt,
    String? publisherId,
    required int versionsCount,
    required int likesCount,
    required bool isDiscontinued,
    String? replacedBy,
    required bool isUnlisted,
    required bool isModerated,
    DateTime? moderatedAt,
    required bool isAdminDeleted,
    DateTime? adminDeletedAt,
    required JsonValue assignedTagsJson,
    required JsonValue deletedVersionsJson,
    JsonValue? publishingConfigJson,
    DateTime? latestAdvisoryAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      name.asExpr,
      createdAt.asExpr,
      updatedAt.asExpr,
      lastVersionPublishedAt.asExpr,
      latestVersion.asExpr,
      latestPublishedAt.asExpr,
      latestPrereleaseVersion.asExpr,
      latestPrereleasePublishedAt.asExpr,
      latestPreviewVersion.asExpr,
      latestPreviewPublishedAt.asExpr,
      publisherId.asExpr,
      versionsCount.asExpr,
      likesCount.asExpr,
      isDiscontinued.asExpr,
      replacedBy.asExpr,
      isUnlisted.asExpr,
      isModerated.asExpr,
      moderatedAt.asExpr,
      isAdminDeleted.asExpr,
      adminDeletedAt.asExpr,
      assignedTagsJson.asExpr,
      deletedVersionsJson.asExpr,
      publishingConfigJson.asExpr,
      latestAdvisoryAt.asExpr,
    ],
  );

  /// Insert row into the `packages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `updatedAt`, `lastVersionPublishedAt`, `latestVersion`, `latestPublishedAt`, `latestPrereleaseVersion`, `latestPrereleasePublishedAt`, `latestPreviewVersion`, `latestPreviewPublishedAt`, `publisherId`, `versionsCount`, `likesCount`, `isDiscontinued`, `replacedBy`, `isUnlisted`, `isModerated`, `moderatedAt`, `isAdminDeleted`, `adminDeletedAt`, `assignedTagsJson`, `deletedVersionsJson`, `publishingConfigJson`, `latestAdvisoryAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageRow> upsertValue({
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastVersionPublishedAt,
    required String latestVersion,
    DateTime? latestPublishedAt,
    String? latestPrereleaseVersion,
    DateTime? latestPrereleasePublishedAt,
    String? latestPreviewVersion,
    DateTime? latestPreviewPublishedAt,
    String? publisherId,
    required int versionsCount,
    required int likesCount,
    required bool isDiscontinued,
    String? replacedBy,
    required bool isUnlisted,
    required bool isModerated,
    DateTime? moderatedAt,
    required bool isAdminDeleted,
    DateTime? adminDeletedAt,
    required JsonValue assignedTagsJson,
    required JsonValue deletedVersionsJson,
    JsonValue? publishingConfigJson,
    DateTime? latestAdvisoryAt,
  }) =>
      insertValue(
            name: name,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastVersionPublishedAt: lastVersionPublishedAt,
            latestVersion: latestVersion,
            latestPublishedAt: latestPublishedAt,
            latestPrereleaseVersion: latestPrereleaseVersion,
            latestPrereleasePublishedAt: latestPrereleasePublishedAt,
            latestPreviewVersion: latestPreviewVersion,
            latestPreviewPublishedAt: latestPreviewPublishedAt,
            publisherId: publisherId,
            versionsCount: versionsCount,
            likesCount: likesCount,
            isDiscontinued: isDiscontinued,
            replacedBy: replacedBy,
            isUnlisted: isUnlisted,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            isAdminDeleted: isAdminDeleted,
            adminDeletedAt: adminDeletedAt,
            assignedTagsJson: assignedTagsJson,
            deletedVersionsJson: deletedVersionsJson,
            publishingConfigJson: publishingConfigJson,
            latestAdvisoryAt: latestAdvisoryAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              lastVersionPublishedAt: excluded.lastVersionPublishedAt,
              latestVersion: excluded.latestVersion,
              latestPublishedAt: excluded.latestPublishedAt,
              latestPrereleaseVersion: excluded.latestPrereleaseVersion,
              latestPrereleasePublishedAt: excluded.latestPrereleasePublishedAt,
              latestPreviewVersion: excluded.latestPreviewVersion,
              latestPreviewPublishedAt: excluded.latestPreviewPublishedAt,
              publisherId: excluded.publisherId,
              versionsCount: excluded.versionsCount,
              likesCount: excluded.likesCount,
              isDiscontinued: excluded.isDiscontinued,
              replacedBy: excluded.replacedBy,
              isUnlisted: excluded.isUnlisted,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              isAdminDeleted: excluded.isAdminDeleted,
              adminDeletedAt: excluded.adminDeletedAt,
              assignedTagsJson: excluded.assignedTagsJson,
              deletedVersionsJson: excluded.deletedVersionsJson,
              publishingConfigJson: excluded.publishingConfigJson,
              latestAdvisoryAt: excluded.latestAdvisoryAt,
            ),
          );

  /// Bulk insert rows into the `packages` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) name,
    required DateTime Function(T row) createdAt,
    required DateTime Function(T row) updatedAt,
    required DateTime Function(T row) lastVersionPublishedAt,
    required String Function(T row) latestVersion,
    DateTime? Function(T row)? latestPublishedAt,
    String? Function(T row)? latestPrereleaseVersion,
    DateTime? Function(T row)? latestPrereleasePublishedAt,
    String? Function(T row)? latestPreviewVersion,
    DateTime? Function(T row)? latestPreviewPublishedAt,
    String? Function(T row)? publisherId,
    required int Function(T row) versionsCount,
    required int Function(T row) likesCount,
    required bool Function(T row) isDiscontinued,
    String? Function(T row)? replacedBy,
    required bool Function(T row) isUnlisted,
    required bool Function(T row) isModerated,
    DateTime? Function(T row)? moderatedAt,
    required bool Function(T row) isAdminDeleted,
    DateTime? Function(T row)? adminDeletedAt,
    required JsonValue Function(T row) assignedTagsJson,
    required JsonValue Function(T row) deletedVersionsJson,
    JsonValue? Function(T row)? publishingConfigJson,
    DateTime? Function(T row)? latestAdvisoryAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      name,
      createdAt,
      updatedAt,
      lastVersionPublishedAt,
      latestVersion,
      latestPublishedAt,
      latestPrereleaseVersion,
      latestPrereleasePublishedAt,
      latestPreviewVersion,
      latestPreviewPublishedAt,
      publisherId,
      versionsCount,
      likesCount,
      isDiscontinued,
      replacedBy,
      isUnlisted,
      isModerated,
      moderatedAt,
      isAdminDeleted,
      adminDeletedAt,
      assignedTagsJson,
      deletedVersionsJson,
      publishingConfigJson,
      latestAdvisoryAt,
    ],
  );

  /// Delete a single row from the `packages` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageRow> delete(String name) =>
      $ForGeneratedCode.deleteSingle(byKey(name), _$PackageRow._$table);
}

/// Extension methods for building queries against the `packages` table.
extension QueryPackageRowExt on Query<(Expr<PackageRow>,)> {
  /// Lookup a single row in `packages` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageRow>,)> byKey(String name) =>
      where((packageRow) => packageRow.name.equalsValue(name)).first;

  /// Update all rows in the `packages` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageRow> update(
    UpdateSet<PackageRow> Function(
      Expr<PackageRow> packageRow,
      UpdateSet<PackageRow> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<DateTime> lastVersionPublishedAt,
        Expr<String> latestVersion,
        Expr<DateTime?> latestPublishedAt,
        Expr<String?> latestPrereleaseVersion,
        Expr<DateTime?> latestPrereleasePublishedAt,
        Expr<String?> latestPreviewVersion,
        Expr<DateTime?> latestPreviewPublishedAt,
        Expr<String?> publisherId,
        Expr<int> versionsCount,
        Expr<int> likesCount,
        Expr<bool> isDiscontinued,
        Expr<String?> replacedBy,
        Expr<bool> isUnlisted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
        Expr<JsonValue> assignedTagsJson,
        Expr<JsonValue> deletedVersionsJson,
        Expr<JsonValue?> publishingConfigJson,
        Expr<DateTime?> latestAdvisoryAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageRow>(
    this,
    _$PackageRow._$table,
    (packageRow) => updateBuilder(
      packageRow,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<DateTime>? lastVersionPublishedAt,
        Expr<String>? latestVersion,
        Expr<DateTime?>? latestPublishedAt,
        Expr<String?>? latestPrereleaseVersion,
        Expr<DateTime?>? latestPrereleasePublishedAt,
        Expr<String?>? latestPreviewVersion,
        Expr<DateTime?>? latestPreviewPublishedAt,
        Expr<String?>? publisherId,
        Expr<int>? versionsCount,
        Expr<int>? likesCount,
        Expr<bool>? isDiscontinued,
        Expr<String?>? replacedBy,
        Expr<bool>? isUnlisted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
        Expr<JsonValue>? assignedTagsJson,
        Expr<JsonValue>? deletedVersionsJson,
        Expr<JsonValue?>? publishingConfigJson,
        Expr<DateTime?>? latestAdvisoryAt,
      }) => $ForGeneratedCode.buildUpdate<PackageRow>([
        name,
        createdAt,
        updatedAt,
        lastVersionPublishedAt,
        latestVersion,
        latestPublishedAt,
        latestPrereleaseVersion,
        latestPrereleasePublishedAt,
        latestPreviewVersion,
        latestPreviewPublishedAt,
        publisherId,
        versionsCount,
        likesCount,
        isDiscontinued,
        replacedBy,
        isUnlisted,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
        assignedTagsJson,
        deletedVersionsJson,
        publishingConfigJson,
        latestAdvisoryAt,
      ]),
    ),
  );

  /// Delete all rows in the `packages` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageRow> delete() =>
      $ForGeneratedCode.delete(this, _$PackageRow._$table);
}

/// Extension methods for building point queries against the `packages` table.
extension QuerySinglePackageRowExt on QuerySingle<(Expr<PackageRow>,)> {
  /// Update the row (if any) in the `packages` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageRow> update(
    UpdateSet<PackageRow> Function(
      Expr<PackageRow> packageRow,
      UpdateSet<PackageRow> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<DateTime> lastVersionPublishedAt,
        Expr<String> latestVersion,
        Expr<DateTime?> latestPublishedAt,
        Expr<String?> latestPrereleaseVersion,
        Expr<DateTime?> latestPrereleasePublishedAt,
        Expr<String?> latestPreviewVersion,
        Expr<DateTime?> latestPreviewPublishedAt,
        Expr<String?> publisherId,
        Expr<int> versionsCount,
        Expr<int> likesCount,
        Expr<bool> isDiscontinued,
        Expr<String?> replacedBy,
        Expr<bool> isUnlisted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
        Expr<JsonValue> assignedTagsJson,
        Expr<JsonValue> deletedVersionsJson,
        Expr<JsonValue?> publishingConfigJson,
        Expr<DateTime?> latestAdvisoryAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageRow>(
    this,
    _$PackageRow._$table,
    (packageRow) => updateBuilder(
      packageRow,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<DateTime>? lastVersionPublishedAt,
        Expr<String>? latestVersion,
        Expr<DateTime?>? latestPublishedAt,
        Expr<String?>? latestPrereleaseVersion,
        Expr<DateTime?>? latestPrereleasePublishedAt,
        Expr<String?>? latestPreviewVersion,
        Expr<DateTime?>? latestPreviewPublishedAt,
        Expr<String?>? publisherId,
        Expr<int>? versionsCount,
        Expr<int>? likesCount,
        Expr<bool>? isDiscontinued,
        Expr<String?>? replacedBy,
        Expr<bool>? isUnlisted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
        Expr<JsonValue>? assignedTagsJson,
        Expr<JsonValue>? deletedVersionsJson,
        Expr<JsonValue?>? publishingConfigJson,
        Expr<DateTime?>? latestAdvisoryAt,
      }) => $ForGeneratedCode.buildUpdate<PackageRow>([
        name,
        createdAt,
        updatedAt,
        lastVersionPublishedAt,
        latestVersion,
        latestPublishedAt,
        latestPrereleaseVersion,
        latestPrereleasePublishedAt,
        latestPreviewVersion,
        latestPreviewPublishedAt,
        publisherId,
        versionsCount,
        likesCount,
        isDiscontinued,
        replacedBy,
        isUnlisted,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
        assignedTagsJson,
        deletedVersionsJson,
        publishingConfigJson,
        latestAdvisoryAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packages` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageRow._$table);
}

/// Extension methods for expressions on a row in the `packages` table.
extension ExpressionPackageRowExt on Expr<PackageRow> {
  Expr<String> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The last modification of the row, updated on every change.
  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The publish time of the most recent version (including retracted ones).
  Expr<DateTime> get lastVersionPublishedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The latest stable version (pre-release versions are deprioritized).
  Expr<String> get latestVersion =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPublishedAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The latest version by semantic version order, including pre-releases.
  Expr<String?> get latestPrereleaseVersion =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPrereleasePublishedAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// The latest version that targets a not yet released SDK.
  Expr<String?> get latestPreviewVersion =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPreviewPublishedAt =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.dateTime);

  /// The owner publisher (null, if the package does not have a publisher).
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// The number of visible versions.
  Expr<int> get versionsCount =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.integer);

  /// The number of users who like the package.
  Expr<int> get likesCount =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.integer);

  Expr<bool> get isDiscontinued =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.boolean);

  Expr<String?> get replacedBy =>
      $ForGeneratedCode.field(this, 14, $ForGeneratedCode.text);

  Expr<bool> get isUnlisted =>
      $ForGeneratedCode.field(this, 15, $ForGeneratedCode.boolean);

  Expr<bool> get isModerated =>
      $ForGeneratedCode.field(this, 16, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 17, $ForGeneratedCode.dateTime);

  Expr<bool> get isAdminDeleted =>
      $ForGeneratedCode.field(this, 18, $ForGeneratedCode.boolean);

  Expr<DateTime?> get adminDeletedAt =>
      $ForGeneratedCode.field(this, 19, $ForGeneratedCode.dateTime);

  /// Tags assigned by the owners or by the administrators.
  Expr<JsonValue> get assignedTagsJson =>
      $ForGeneratedCode.field(this, 20, $ForGeneratedCode.jsonValue);

  /// Versions that were removed and must not be re-uploaded.
  Expr<JsonValue> get deletedVersionsJson =>
      $ForGeneratedCode.field(this, 21, $ForGeneratedCode.jsonValue);

  /// The configuration for automated and manual publishing.
  Expr<JsonValue?> get publishingConfigJson =>
      $ForGeneratedCode.field(this, 22, $ForGeneratedCode.jsonValue);

  /// The last time a security advisory affecting the package was synced.
  Expr<DateTime?> get latestAdvisoryAt =>
      $ForGeneratedCode.field(this, 23, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packageLikes` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageLike] rows,
  /// where [PackageLike.package]
  /// references [PackageRow.name]
  /// in this row.
  SubQuery<(Expr<PackageLike>,)> get likes => $ForGeneratedCode
      .subqueryTable(_$PackageLike._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Get [SubQuery] of rows from the `packageUploaders` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageUploader] rows,
  /// where [PackageUploader.package]
  /// references [PackageRow.name]
  /// in this row.
  SubQuery<(Expr<PackageUploader>,)> get uploaders => $ForGeneratedCode
      .subqueryTable(_$PackageUploader._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Get [SubQuery] of rows from the `packageVersions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageVersionRow] rows,
  /// where [PackageVersionRow.package]
  /// references [PackageRow.name]
  /// in this row.
  SubQuery<(Expr<PackageVersionRow>,)> get versions => $ForGeneratedCode
      .subqueryTable(_$PackageVersionRow._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Do a subquery lookup of the row from table
  /// `publishers` referenced in
  /// [publisherId].
  ///
  /// The gets the row from table `publishers` where
  /// [PublisherRow.publisherId]
  /// is equal to [publisherId], if any.
  Expr<PublisherRow?> get publisher => $ForGeneratedCode
      .subqueryTable(_$PublisherRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId))
      .first;
}

extension ExpressionNullablePackageRowExt on Expr<PackageRow?> {
  Expr<String?> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The last modification of the row, updated on every change.
  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The publish time of the most recent version (including retracted ones).
  Expr<DateTime?> get lastVersionPublishedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The latest stable version (pre-release versions are deprioritized).
  Expr<String?> get latestVersion =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPublishedAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  /// The latest version by semantic version order, including pre-releases.
  Expr<String?> get latestPrereleaseVersion =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPrereleasePublishedAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// The latest version that targets a not yet released SDK.
  Expr<String?> get latestPreviewVersion =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.text);

  Expr<DateTime?> get latestPreviewPublishedAt =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.dateTime);

  /// The owner publisher (null, if the package does not have a publisher).
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.text);

  /// The number of visible versions.
  Expr<int?> get versionsCount =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.integer);

  /// The number of users who like the package.
  Expr<int?> get likesCount =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.integer);

  Expr<bool?> get isDiscontinued =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.boolean);

  Expr<String?> get replacedBy =>
      $ForGeneratedCode.field(this, 14, $ForGeneratedCode.text);

  Expr<bool?> get isUnlisted =>
      $ForGeneratedCode.field(this, 15, $ForGeneratedCode.boolean);

  Expr<bool?> get isModerated =>
      $ForGeneratedCode.field(this, 16, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 17, $ForGeneratedCode.dateTime);

  Expr<bool?> get isAdminDeleted =>
      $ForGeneratedCode.field(this, 18, $ForGeneratedCode.boolean);

  Expr<DateTime?> get adminDeletedAt =>
      $ForGeneratedCode.field(this, 19, $ForGeneratedCode.dateTime);

  /// Tags assigned by the owners or by the administrators.
  Expr<JsonValue?> get assignedTagsJson =>
      $ForGeneratedCode.field(this, 20, $ForGeneratedCode.jsonValue);

  /// Versions that were removed and must not be re-uploaded.
  Expr<JsonValue?> get deletedVersionsJson =>
      $ForGeneratedCode.field(this, 21, $ForGeneratedCode.jsonValue);

  /// The configuration for automated and manual publishing.
  Expr<JsonValue?> get publishingConfigJson =>
      $ForGeneratedCode.field(this, 22, $ForGeneratedCode.jsonValue);

  /// The last time a security advisory affecting the package was synced.
  Expr<DateTime?> get latestAdvisoryAt =>
      $ForGeneratedCode.field(this, 23, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packageLikes` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageLike] rows,
  /// where [PackageLike.package]
  /// references [PackageRow.name]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageLike>,)> get likes => $ForGeneratedCode
      .subqueryTable(_$PackageLike._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Get [SubQuery] of rows from the `packageUploaders` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageUploader] rows,
  /// where [PackageUploader.package]
  /// references [PackageRow.name]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageUploader>,)> get uploaders => $ForGeneratedCode
      .subqueryTable(_$PackageUploader._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Get [SubQuery] of rows from the `packageVersions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageVersionRow] rows,
  /// where [PackageVersionRow.package]
  /// references [PackageRow.name]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageVersionRow>,)> get versions => $ForGeneratedCode
      .subqueryTable(_$PackageVersionRow._$table)
      .where((r) => r.package.equalsUnlessNull(name));

  /// Do a subquery lookup of the row from table
  /// `publishers` referenced in
  /// [publisherId].
  ///
  /// The gets the row from table `publishers` where
  /// [PublisherRow.publisherId]
  /// is equal to [publisherId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PublisherRow?> get publisher => $ForGeneratedCode
      .subqueryTable(_$PublisherRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => name.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPackageRowPackageLikeExt
    on InnerJoin<(Expr<PackageRow>,), (Expr<PackageLike>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageLike.package].
  Query<(Expr<PackageRow>, Expr<PackageLike>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension LeftJoinPackageRowPackageLikeExt
    on LeftJoin<(Expr<PackageRow>,), (Expr<PackageLike>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageLike.package].
  Query<(Expr<PackageRow>, Expr<PackageLike?>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension RightJoinPackageRowPackageLikeExt
    on RightJoin<(Expr<PackageRow>,), (Expr<PackageLike>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageLike.package].
  Query<(Expr<PackageRow?>, Expr<PackageLike>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension InnerJoinPackageRowPackageUploaderExt
    on InnerJoin<(Expr<PackageRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageUploader.package].
  Query<(Expr<PackageRow>, Expr<PackageUploader>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension LeftJoinPackageRowPackageUploaderExt
    on LeftJoin<(Expr<PackageRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageUploader.package].
  Query<(Expr<PackageRow>, Expr<PackageUploader?>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension RightJoinPackageRowPackageUploaderExt
    on RightJoin<(Expr<PackageRow>,), (Expr<PackageUploader>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageUploader.package].
  Query<(Expr<PackageRow?>, Expr<PackageUploader>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension InnerJoinPackageRowPackageVersionRowExt
    on InnerJoin<(Expr<PackageRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageVersionRow.package].
  Query<(Expr<PackageRow>, Expr<PackageVersionRow>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension LeftJoinPackageRowPackageVersionRowExt
    on LeftJoin<(Expr<PackageRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageVersionRow.package].
  Query<(Expr<PackageRow>, Expr<PackageVersionRow?>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension RightJoinPackageRowPackageVersionRowExt
    on RightJoin<(Expr<PackageRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageRow.name] = [PackageVersionRow.package].
  Query<(Expr<PackageRow?>, Expr<PackageVersionRow>)> usingPackageRow() =>
      on((a, b) => a.name.equalsUnlessNull(b.package));
}

extension InnerJoinPackageRowPublisherRowExt
    on InnerJoin<(Expr<PackageRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PackageRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PackageRow>, Expr<PublisherRow>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

extension LeftJoinPackageRowPublisherRowExt
    on LeftJoin<(Expr<PackageRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PackageRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PackageRow>, Expr<PublisherRow?>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

extension RightJoinPackageRowPublisherRowExt
    on RightJoin<(Expr<PackageRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PackageRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PackageRow?>, Expr<PublisherRow>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

/// `Table<PackageRow>` conflict targets for use with `.onConflict`.
enum PackageRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `name`.
  primaryKey(['name']);

  const PackageRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageRowExt on Insert<PackageRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageRow> onConflict(PackageRowConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageRowExt on InsertOnConflict<PackageRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageRow> update(
    UpdateSet<PackageRow> Function(
      Expr<PackageRow> packageRow,
      Expr<PackageRow> excluded,
      UpdateSet<PackageRow> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<DateTime> lastVersionPublishedAt,
        Expr<String> latestVersion,
        Expr<DateTime?> latestPublishedAt,
        Expr<String?> latestPrereleaseVersion,
        Expr<DateTime?> latestPrereleasePublishedAt,
        Expr<String?> latestPreviewVersion,
        Expr<DateTime?> latestPreviewPublishedAt,
        Expr<String?> publisherId,
        Expr<int> versionsCount,
        Expr<int> likesCount,
        Expr<bool> isDiscontinued,
        Expr<String?> replacedBy,
        Expr<bool> isUnlisted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
        Expr<JsonValue> assignedTagsJson,
        Expr<JsonValue> deletedVersionsJson,
        Expr<JsonValue?> publishingConfigJson,
        Expr<DateTime?> latestAdvisoryAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageRow>(
    this,
    (packageRow, excluded) => updateBuilder(
      packageRow,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<DateTime>? lastVersionPublishedAt,
        Expr<String>? latestVersion,
        Expr<DateTime?>? latestPublishedAt,
        Expr<String?>? latestPrereleaseVersion,
        Expr<DateTime?>? latestPrereleasePublishedAt,
        Expr<String?>? latestPreviewVersion,
        Expr<DateTime?>? latestPreviewPublishedAt,
        Expr<String?>? publisherId,
        Expr<int>? versionsCount,
        Expr<int>? likesCount,
        Expr<bool>? isDiscontinued,
        Expr<String?>? replacedBy,
        Expr<bool>? isUnlisted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
        Expr<JsonValue>? assignedTagsJson,
        Expr<JsonValue>? deletedVersionsJson,
        Expr<JsonValue?>? publishingConfigJson,
        Expr<DateTime?>? latestAdvisoryAt,
      }) => $ForGeneratedCode.buildUpdate<PackageRow>([
        name,
        createdAt,
        updatedAt,
        lastVersionPublishedAt,
        latestVersion,
        latestPublishedAt,
        latestPrereleaseVersion,
        latestPrereleasePublishedAt,
        latestPreviewVersion,
        latestPreviewPublishedAt,
        publisherId,
        versionsCount,
        likesCount,
        isDiscontinued,
        replacedBy,
        isUnlisted,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
        assignedTagsJson,
        deletedVersionsJson,
        publishingConfigJson,
        latestAdvisoryAt,
      ]),
    ),
  );
}

extension InsertSinglePackageRowExt on InsertSingle<PackageRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageRow> onConflict(PackageRowConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageRowExt
    on InsertOnConflictSingle<PackageRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageRow> update(
    UpdateSet<PackageRow> Function(
      Expr<PackageRow> packageRow,
      Expr<PackageRow> excluded,
      UpdateSet<PackageRow> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<DateTime> lastVersionPublishedAt,
        Expr<String> latestVersion,
        Expr<DateTime?> latestPublishedAt,
        Expr<String?> latestPrereleaseVersion,
        Expr<DateTime?> latestPrereleasePublishedAt,
        Expr<String?> latestPreviewVersion,
        Expr<DateTime?> latestPreviewPublishedAt,
        Expr<String?> publisherId,
        Expr<int> versionsCount,
        Expr<int> likesCount,
        Expr<bool> isDiscontinued,
        Expr<String?> replacedBy,
        Expr<bool> isUnlisted,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
        Expr<JsonValue> assignedTagsJson,
        Expr<JsonValue> deletedVersionsJson,
        Expr<JsonValue?> publishingConfigJson,
        Expr<DateTime?> latestAdvisoryAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageRow>(
    this,
    (packageRow, excluded) => updateBuilder(
      packageRow,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<DateTime>? lastVersionPublishedAt,
        Expr<String>? latestVersion,
        Expr<DateTime?>? latestPublishedAt,
        Expr<String?>? latestPrereleaseVersion,
        Expr<DateTime?>? latestPrereleasePublishedAt,
        Expr<String?>? latestPreviewVersion,
        Expr<DateTime?>? latestPreviewPublishedAt,
        Expr<String?>? publisherId,
        Expr<int>? versionsCount,
        Expr<int>? likesCount,
        Expr<bool>? isDiscontinued,
        Expr<String?>? replacedBy,
        Expr<bool>? isUnlisted,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
        Expr<JsonValue>? assignedTagsJson,
        Expr<JsonValue>? deletedVersionsJson,
        Expr<JsonValue?>? publishingConfigJson,
        Expr<DateTime?>? latestAdvisoryAt,
      }) => $ForGeneratedCode.buildUpdate<PackageRow>([
        name,
        createdAt,
        updatedAt,
        lastVersionPublishedAt,
        latestVersion,
        latestPublishedAt,
        latestPrereleaseVersion,
        latestPrereleasePublishedAt,
        latestPreviewVersion,
        latestPreviewPublishedAt,
        publisherId,
        versionsCount,
        likesCount,
        isDiscontinued,
        replacedBy,
        isUnlisted,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
        assignedTagsJson,
        deletedVersionsJson,
        publishingConfigJson,
        latestAdvisoryAt,
      ]),
    ),
  );
}

final class _$PackageUploader extends PackageUploader {
  _$PackageUploader._(this.package, this.userId);

  @override
  final String package;

  @override
  final String userId;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_uploaders',
    columns: <String>['package', 'user_id'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['package', 'user_id'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'packageRow',
        columns: ['package'],
        referencedTable: 'packages',
        referencedColumns: ['name'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'userRow',
        columns: ['user_id'],
        referencedTable: 'users',
        referencedColumns: ['user_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: 'userPackage',
        sqlName: 'user_package',
        columns: ['user_id', 'package'],
      ),
    ],
    readRow: _$PackageUploader._$fromDatabase,
  );

  static PackageUploader? _$fromDatabase(RowReader row) {
    final package = row.readString();
    final userId = row.readString();
    if (package == null && userId == null) {
      return null;
    }
    return _$PackageUploader._(package!, userId!);
  }

  @override
  String toString() =>
      'PackageUploader(package: "$package", userId: "$userId")';
}

/// Extension methods for table defined in [PackageUploader].
extension TablePackageUploaderExt on Table<PackageUploader> {
  /// Insert row into the `packageUploaders` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageUploader> insert({
    required Expr<String> package,
    required Expr<String> userId,
  }) => $ForGeneratedCode.insertInto(table: this, values: [package, userId]);

  /// Insert row into the `packageUploaders` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageUploader> upsert({
    required Expr<String> package,
    required Expr<String> userId,
  }) => insert(
    package: package,
    userId: userId,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Insert row into the `packageUploaders` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageUploader> insertValue({
    required String package,
    required String userId,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [package.asExpr, userId.asExpr],
  );

  /// Insert row into the `packageUploaders` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageUploader> upsertValue({
    required String package,
    required String userId,
  }) => insertValue(
    package: package,
    userId: userId,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Bulk insert rows into the `packageUploaders` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageUploader> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) package,
    required String Function(T row) userId,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [package, userId],
  );

  /// Delete a single row from the `packageUploaders` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageUploader> delete(String package, String userId) =>
      $ForGeneratedCode.deleteSingle(
        byKey(package, userId),
        _$PackageUploader._$table,
      );
}

/// Extension methods for building queries against the `packageUploaders` table.
extension QueryPackageUploaderExt on Query<(Expr<PackageUploader>,)> {
  /// Lookup a single row in `packageUploaders` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageUploader>,)> byKey(String package, String userId) =>
      where(
        (packageUploader) =>
            packageUploader.package.equalsValue(package) &
            packageUploader.userId.equalsValue(userId),
      ).first;

  /// Update all rows in the `packageUploaders` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageUploader> update(
    UpdateSet<PackageUploader> Function(
      Expr<PackageUploader> packageUploader,
      UpdateSet<PackageUploader> Function({
        Expr<String> package,
        Expr<String> userId,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageUploader>(
    this,
    _$PackageUploader._$table,
    (packageUploader) => updateBuilder(
      packageUploader,
      ({Expr<String>? package, Expr<String>? userId}) =>
          $ForGeneratedCode.buildUpdate<PackageUploader>([package, userId]),
    ),
  );

  /// Delete all rows in the `packageUploaders` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageUploader> delete() =>
      $ForGeneratedCode.delete(this, _$PackageUploader._$table);
}

/// Extension methods for building point queries against the `packageUploaders` table.
extension QuerySinglePackageUploaderExt
    on QuerySingle<(Expr<PackageUploader>,)> {
  /// Update the row (if any) in the `packageUploaders` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageUploader> update(
    UpdateSet<PackageUploader> Function(
      Expr<PackageUploader> packageUploader,
      UpdateSet<PackageUploader> Function({
        Expr<String> package,
        Expr<String> userId,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageUploader>(
    this,
    _$PackageUploader._$table,
    (packageUploader) => updateBuilder(
      packageUploader,
      ({Expr<String>? package, Expr<String>? userId}) =>
          $ForGeneratedCode.buildUpdate<PackageUploader>([package, userId]),
    ),
  );

  /// Delete the row (if any) in the `packageUploaders` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageUploader> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageUploader._$table);
}

/// Extension methods for expressions on a row in the `packageUploaders` table.
extension ExpressionPackageUploaderExt on Expr<PackageUploader> {
  Expr<String> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package].
  Expr<PackageRow> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first
      .asNotNull();

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId].
  Expr<UserRow> get userRow => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first
      .asNotNull();
}

extension ExpressionNullablePackageUploaderExt on Expr<PackageUploader?> {
  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PackageRow?> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first;

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<UserRow?> get userRow => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => package.isNotNull() & userId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPackageUploaderPackageRowExt
    on InnerJoin<(Expr<PackageUploader>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.package] = [PackageRow.name].
  Query<(Expr<PackageUploader>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension LeftJoinPackageUploaderPackageRowExt
    on LeftJoin<(Expr<PackageUploader>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.package] = [PackageRow.name].
  Query<(Expr<PackageUploader>, Expr<PackageRow?>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension RightJoinPackageUploaderPackageRowExt
    on RightJoin<(Expr<PackageUploader>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.package] = [PackageRow.name].
  Query<(Expr<PackageUploader?>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension InnerJoinPackageUploaderUserRowExt
    on InnerJoin<(Expr<PackageUploader>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.userId] = [UserRow.userId].
  Query<(Expr<PackageUploader>, Expr<UserRow>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension LeftJoinPackageUploaderUserRowExt
    on LeftJoin<(Expr<PackageUploader>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.userId] = [UserRow.userId].
  Query<(Expr<PackageUploader>, Expr<UserRow?>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension RightJoinPackageUploaderUserRowExt
    on RightJoin<(Expr<PackageUploader>,), (Expr<UserRow>,)> {
  /// Join using the `userRow` _foreign key_.
  ///
  /// This will match rows where [PackageUploader.userId] = [UserRow.userId].
  Query<(Expr<PackageUploader?>, Expr<UserRow>)> usingUserRow() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

/// `Table<PackageUploader>` conflict targets for use with `.onConflict`.
enum PackageUploaderConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `package`, `userId`.
  primaryKey(['package', 'user_id']);

  const PackageUploaderConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageUploaderExt on Insert<PackageUploader> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageUploader, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageUploader> onConflict(
    PackageUploaderConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageUploaderExt
    on InsertOnConflict<PackageUploader> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageUploader` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageUploader> update(
    UpdateSet<PackageUploader> Function(
      Expr<PackageUploader> packageUploader,
      Expr<PackageUploader> excluded,
      UpdateSet<PackageUploader> Function({
        Expr<String> package,
        Expr<String> userId,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageUploader>(
    this,
    (packageUploader, excluded) => updateBuilder(
      packageUploader,
      excluded,
      ({Expr<String>? package, Expr<String>? userId}) =>
          $ForGeneratedCode.buildUpdate<PackageUploader>([package, userId]),
    ),
  );
}

extension InsertSinglePackageUploaderExt on InsertSingle<PackageUploader> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageUploader, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageUploader> onConflict(
    PackageUploaderConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageUploaderExt
    on InsertOnConflictSingle<PackageUploader> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageUploader` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageUploader> update(
    UpdateSet<PackageUploader> Function(
      Expr<PackageUploader> packageUploader,
      Expr<PackageUploader> excluded,
      UpdateSet<PackageUploader> Function({
        Expr<String> package,
        Expr<String> userId,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageUploader>(
    this,
    (packageUploader, excluded) => updateBuilder(
      packageUploader,
      excluded,
      ({Expr<String>? package, Expr<String>? userId}) =>
          $ForGeneratedCode.buildUpdate<PackageUploader>([package, userId]),
    ),
  );
}

final class _$PackageVersionRow extends PackageVersionRow {
  _$PackageVersionRow._(
    this.package,
    this.version,
    this.createdAt,
    this.sha256,
    this.pubspecJson,
    this.librariesJson,
    this.uploader,
    this.publisherId,
    this.isRetracted,
    this.retractedAt,
    this.isModerated,
    this.moderatedAt,
    this.isAdminDeleted,
    this.adminDeletedAt,
  );

  @override
  final String package;

  @override
  final String version;

  @override
  final DateTime createdAt;

  @override
  final Uint8List? sha256;

  @override
  final JsonValue pubspecJson;

  @override
  final JsonValue librariesJson;

  @override
  final String uploader;

  @override
  final String? publisherId;

  @override
  final bool isRetracted;

  @override
  final DateTime? retractedAt;

  @override
  final bool isModerated;

  @override
  final DateTime? moderatedAt;

  @override
  final bool isAdminDeleted;

  @override
  final DateTime? adminDeletedAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_versions',
    columns: <String>[
      'package',
      'version',
      'created_at',
      'sha256',
      'pubspec_json',
      'libraries_json',
      'uploader',
      'publisher_id',
      'is_retracted',
      'retracted_at',
      'is_moderated',
      'moderated_at',
      'is_admin_deleted',
      'admin_deleted_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.blob,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['package', 'version'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'packageRow',
        columns: ['package'],
        referencedTable: 'packages',
        referencedColumns: ['name'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['created_at'],
      ),
    ],
    readRow: _$PackageVersionRow._$fromDatabase,
  );

  static PackageVersionRow? _$fromDatabase(RowReader row) {
    final package = row.readString();
    final version = row.readString();
    final createdAt = row.readDateTime();
    final sha256 = row.readUint8List();
    final pubspecJson = row.readJsonValue();
    final librariesJson = row.readJsonValue();
    final uploader = row.readString();
    final publisherId = row.readString();
    final isRetracted = row.readBool();
    final retractedAt = row.readDateTime();
    final isModerated = row.readBool();
    final moderatedAt = row.readDateTime();
    final isAdminDeleted = row.readBool();
    final adminDeletedAt = row.readDateTime();
    if (package == null &&
        version == null &&
        createdAt == null &&
        sha256 == null &&
        pubspecJson == null &&
        librariesJson == null &&
        uploader == null &&
        publisherId == null &&
        isRetracted == null &&
        retractedAt == null &&
        isModerated == null &&
        moderatedAt == null &&
        isAdminDeleted == null &&
        adminDeletedAt == null) {
      return null;
    }
    return _$PackageVersionRow._(
      package!,
      version!,
      createdAt!,
      sha256,
      pubspecJson!,
      librariesJson!,
      uploader!,
      publisherId,
      isRetracted!,
      retractedAt,
      isModerated!,
      moderatedAt,
      isAdminDeleted!,
      adminDeletedAt,
    );
  }

  @override
  String toString() =>
      'PackageVersionRow(package: "$package", version: "$version", createdAt: "$createdAt", sha256: "$sha256", pubspecJson: "$pubspecJson", librariesJson: "$librariesJson", uploader: "$uploader", publisherId: "$publisherId", isRetracted: "$isRetracted", retractedAt: "$retractedAt", isModerated: "$isModerated", moderatedAt: "$moderatedAt", isAdminDeleted: "$isAdminDeleted", adminDeletedAt: "$adminDeletedAt")';
}

/// Extension methods for table defined in [PackageVersionRow].
extension TablePackageVersionRowExt on Table<PackageVersionRow> {
  /// Insert row into the `packageVersions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageVersionRow> insert({
    required Expr<String> package,
    required Expr<String> version,
    required Expr<DateTime> createdAt,
    Expr<Uint8List?>? sha256,
    required Expr<JsonValue> pubspecJson,
    required Expr<JsonValue> librariesJson,
    required Expr<String> uploader,
    Expr<String?>? publisherId,
    required Expr<bool> isRetracted,
    Expr<DateTime?>? retractedAt,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    required Expr<bool> isAdminDeleted,
    Expr<DateTime?>? adminDeletedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      package,
      version,
      createdAt,
      sha256,
      pubspecJson,
      librariesJson,
      uploader,
      publisherId,
      isRetracted,
      retractedAt,
      isModerated,
      moderatedAt,
      isAdminDeleted,
      adminDeletedAt,
    ],
  );

  /// Insert row into the `packageVersions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `sha256`, `pubspecJson`, `librariesJson`, `uploader`, `publisherId`, `isRetracted`, `retractedAt`, `isModerated`, `moderatedAt`, `isAdminDeleted`, `adminDeletedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageVersionRow> upsert({
    required Expr<String> package,
    required Expr<String> version,
    required Expr<DateTime> createdAt,
    Expr<Uint8List?>? sha256,
    required Expr<JsonValue> pubspecJson,
    required Expr<JsonValue> librariesJson,
    required Expr<String> uploader,
    Expr<String?>? publisherId,
    required Expr<bool> isRetracted,
    Expr<DateTime?>? retractedAt,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
    required Expr<bool> isAdminDeleted,
    Expr<DateTime?>? adminDeletedAt,
  }) =>
      insert(
            package: package,
            version: version,
            createdAt: createdAt,
            sha256: sha256,
            pubspecJson: pubspecJson,
            librariesJson: librariesJson,
            uploader: uploader,
            publisherId: publisherId,
            isRetracted: isRetracted,
            retractedAt: retractedAt,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            isAdminDeleted: isAdminDeleted,
            adminDeletedAt: adminDeletedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              sha256: excluded.sha256,
              pubspecJson: excluded.pubspecJson,
              librariesJson: excluded.librariesJson,
              uploader: excluded.uploader,
              publisherId: excluded.publisherId,
              isRetracted: excluded.isRetracted,
              retractedAt: excluded.retractedAt,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              isAdminDeleted: excluded.isAdminDeleted,
              adminDeletedAt: excluded.adminDeletedAt,
            ),
          );

  /// Insert row into the `packageVersions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageVersionRow> insertValue({
    required String package,
    required String version,
    required DateTime createdAt,
    Uint8List? sha256,
    required JsonValue pubspecJson,
    required JsonValue librariesJson,
    required String uploader,
    String? publisherId,
    required bool isRetracted,
    DateTime? retractedAt,
    required bool isModerated,
    DateTime? moderatedAt,
    required bool isAdminDeleted,
    DateTime? adminDeletedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      package.asExpr,
      version.asExpr,
      createdAt.asExpr,
      sha256.asExpr,
      pubspecJson.asExpr,
      librariesJson.asExpr,
      uploader.asExpr,
      publisherId.asExpr,
      isRetracted.asExpr,
      retractedAt.asExpr,
      isModerated.asExpr,
      moderatedAt.asExpr,
      isAdminDeleted.asExpr,
      adminDeletedAt.asExpr,
    ],
  );

  /// Insert row into the `packageVersions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `sha256`, `pubspecJson`, `librariesJson`, `uploader`, `publisherId`, `isRetracted`, `retractedAt`, `isModerated`, `moderatedAt`, `isAdminDeleted`, `adminDeletedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageVersionRow> upsertValue({
    required String package,
    required String version,
    required DateTime createdAt,
    Uint8List? sha256,
    required JsonValue pubspecJson,
    required JsonValue librariesJson,
    required String uploader,
    String? publisherId,
    required bool isRetracted,
    DateTime? retractedAt,
    required bool isModerated,
    DateTime? moderatedAt,
    required bool isAdminDeleted,
    DateTime? adminDeletedAt,
  }) =>
      insertValue(
            package: package,
            version: version,
            createdAt: createdAt,
            sha256: sha256,
            pubspecJson: pubspecJson,
            librariesJson: librariesJson,
            uploader: uploader,
            publisherId: publisherId,
            isRetracted: isRetracted,
            retractedAt: retractedAt,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
            isAdminDeleted: isAdminDeleted,
            adminDeletedAt: adminDeletedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              sha256: excluded.sha256,
              pubspecJson: excluded.pubspecJson,
              librariesJson: excluded.librariesJson,
              uploader: excluded.uploader,
              publisherId: excluded.publisherId,
              isRetracted: excluded.isRetracted,
              retractedAt: excluded.retractedAt,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
              isAdminDeleted: excluded.isAdminDeleted,
              adminDeletedAt: excluded.adminDeletedAt,
            ),
          );

  /// Bulk insert rows into the `packageVersions` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageVersionRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) package,
    required String Function(T row) version,
    required DateTime Function(T row) createdAt,
    Uint8List? Function(T row)? sha256,
    required JsonValue Function(T row) pubspecJson,
    required JsonValue Function(T row) librariesJson,
    required String Function(T row) uploader,
    String? Function(T row)? publisherId,
    required bool Function(T row) isRetracted,
    DateTime? Function(T row)? retractedAt,
    required bool Function(T row) isModerated,
    DateTime? Function(T row)? moderatedAt,
    required bool Function(T row) isAdminDeleted,
    DateTime? Function(T row)? adminDeletedAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      package,
      version,
      createdAt,
      sha256,
      pubspecJson,
      librariesJson,
      uploader,
      publisherId,
      isRetracted,
      retractedAt,
      isModerated,
      moderatedAt,
      isAdminDeleted,
      adminDeletedAt,
    ],
  );

  /// Delete a single row from the `packageVersions` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageVersionRow> delete(String package, String version) =>
      $ForGeneratedCode.deleteSingle(
        byKey(package, version),
        _$PackageVersionRow._$table,
      );
}

/// Extension methods for building queries against the `packageVersions` table.
extension QueryPackageVersionRowExt on Query<(Expr<PackageVersionRow>,)> {
  /// Lookup a single row in `packageVersions` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageVersionRow>,)> byKey(
    String package,
    String version,
  ) => where(
    (packageVersionRow) =>
        packageVersionRow.package.equalsValue(package) &
        packageVersionRow.version.equalsValue(version),
  ).first;

  /// Update all rows in the `packageVersions` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageVersionRow> update(
    UpdateSet<PackageVersionRow> Function(
      Expr<PackageVersionRow> packageVersionRow,
      UpdateSet<PackageVersionRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> createdAt,
        Expr<Uint8List?> sha256,
        Expr<JsonValue> pubspecJson,
        Expr<JsonValue> librariesJson,
        Expr<String> uploader,
        Expr<String?> publisherId,
        Expr<bool> isRetracted,
        Expr<DateTime?> retractedAt,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageVersionRow>(
    this,
    _$PackageVersionRow._$table,
    (packageVersionRow) => updateBuilder(
      packageVersionRow,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? createdAt,
        Expr<Uint8List?>? sha256,
        Expr<JsonValue>? pubspecJson,
        Expr<JsonValue>? librariesJson,
        Expr<String>? uploader,
        Expr<String?>? publisherId,
        Expr<bool>? isRetracted,
        Expr<DateTime?>? retractedAt,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionRow>([
        package,
        version,
        createdAt,
        sha256,
        pubspecJson,
        librariesJson,
        uploader,
        publisherId,
        isRetracted,
        retractedAt,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
      ]),
    ),
  );

  /// Delete all rows in the `packageVersions` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageVersionRow> delete() =>
      $ForGeneratedCode.delete(this, _$PackageVersionRow._$table);
}

/// Extension methods for building point queries against the `packageVersions` table.
extension QuerySinglePackageVersionRowExt
    on QuerySingle<(Expr<PackageVersionRow>,)> {
  /// Update the row (if any) in the `packageVersions` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageVersionRow> update(
    UpdateSet<PackageVersionRow> Function(
      Expr<PackageVersionRow> packageVersionRow,
      UpdateSet<PackageVersionRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> createdAt,
        Expr<Uint8List?> sha256,
        Expr<JsonValue> pubspecJson,
        Expr<JsonValue> librariesJson,
        Expr<String> uploader,
        Expr<String?> publisherId,
        Expr<bool> isRetracted,
        Expr<DateTime?> retractedAt,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageVersionRow>(
    this,
    _$PackageVersionRow._$table,
    (packageVersionRow) => updateBuilder(
      packageVersionRow,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? createdAt,
        Expr<Uint8List?>? sha256,
        Expr<JsonValue>? pubspecJson,
        Expr<JsonValue>? librariesJson,
        Expr<String>? uploader,
        Expr<String?>? publisherId,
        Expr<bool>? isRetracted,
        Expr<DateTime?>? retractedAt,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionRow>([
        package,
        version,
        createdAt,
        sha256,
        pubspecJson,
        librariesJson,
        uploader,
        publisherId,
        isRetracted,
        retractedAt,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packageVersions` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageVersionRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageVersionRow._$table);
}

/// Extension methods for expressions on a row in the `packageVersions` table.
extension ExpressionPackageVersionRowExt on Expr<PackageVersionRow> {
  Expr<String> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get version =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The SHA-256 hash of the canonical archive file.
  Expr<Uint8List?> get sha256 =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.blob);

  Expr<JsonValue> get pubspecJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// The public libraries of the version.
  Expr<JsonValue> get librariesJson =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.jsonValue);

  /// The `User.userId` of the uploader, or a `service:` prefixed agent id.
  Expr<String> get uploader =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The publisher id at the time of the upload.
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  Expr<bool> get isRetracted =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.boolean);

  Expr<DateTime?> get retractedAt =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.dateTime);

  Expr<bool> get isModerated =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.dateTime);

  Expr<bool> get isAdminDeleted =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.boolean);

  Expr<DateTime?> get adminDeletedAt =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packageVersionAssets` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageVersionAssetRow] rows,
  /// where [PackageVersionAssetRow.package], [PackageVersionAssetRow.version]
  /// references [PackageVersionRow.package], [PackageVersionRow.version]
  /// in this row.
  SubQuery<(Expr<PackageVersionAssetRow>,)> get assets => $ForGeneratedCode
      .subqueryTable(_$PackageVersionAssetRow._$table)
      .where(
        (r) =>
            r.package.equalsUnlessNull(package) &
            r.version.equalsUnlessNull(version),
      );

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package].
  Expr<PackageRow> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first
      .asNotNull();
}

extension ExpressionNullablePackageVersionRowExt on Expr<PackageVersionRow?> {
  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get version =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The SHA-256 hash of the canonical archive file.
  Expr<Uint8List?> get sha256 =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.blob);

  Expr<JsonValue?> get pubspecJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// The public libraries of the version.
  Expr<JsonValue?> get librariesJson =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.jsonValue);

  /// The `User.userId` of the uploader, or a `service:` prefixed agent id.
  Expr<String?> get uploader =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// The publisher id at the time of the upload.
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  Expr<bool?> get isRetracted =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.boolean);

  Expr<DateTime?> get retractedAt =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.dateTime);

  Expr<bool?> get isModerated =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 11, $ForGeneratedCode.dateTime);

  Expr<bool?> get isAdminDeleted =>
      $ForGeneratedCode.field(this, 12, $ForGeneratedCode.boolean);

  Expr<DateTime?> get adminDeletedAt =>
      $ForGeneratedCode.field(this, 13, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packageVersionAssets` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageVersionAssetRow] rows,
  /// where [PackageVersionAssetRow.package], [PackageVersionAssetRow.version]
  /// references [PackageVersionRow.package], [PackageVersionRow.version]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageVersionAssetRow>,)> get assets => $ForGeneratedCode
      .subqueryTable(_$PackageVersionAssetRow._$table)
      .where(
        (r) =>
            r.package.equalsUnlessNull(package) &
            r.version.equalsUnlessNull(version),
      );

  /// Do a subquery lookup of the row from table
  /// `packages` referenced in
  /// [package].
  ///
  /// The gets the row from table `packages` where
  /// [PackageRow.name]
  /// is equal to [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PackageRow?> get packageRow => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.name.equalsUnlessNull(package))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => package.isNotNull() & version.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPackageVersionRowPackageVersionAssetRowExt
    on InnerJoin<(Expr<PackageVersionRow>,), (Expr<PackageVersionAssetRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageVersionAssetRow.package] and [PackageVersionRow.version] = [PackageVersionAssetRow.version].
  Query<(Expr<PackageVersionRow>, Expr<PackageVersionAssetRow>)>
  usingParent() => on(
    (a, b) =>
        a.package.equalsUnlessNull(b.package) &
        a.version.equalsUnlessNull(b.version),
  );
}

extension LeftJoinPackageVersionRowPackageVersionAssetRowExt
    on LeftJoin<(Expr<PackageVersionRow>,), (Expr<PackageVersionAssetRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageVersionAssetRow.package] and [PackageVersionRow.version] = [PackageVersionAssetRow.version].
  Query<(Expr<PackageVersionRow>, Expr<PackageVersionAssetRow?>)>
  usingParent() => on(
    (a, b) =>
        a.package.equalsUnlessNull(b.package) &
        a.version.equalsUnlessNull(b.version),
  );
}

extension RightJoinPackageVersionRowPackageVersionAssetRowExt
    on RightJoin<(Expr<PackageVersionRow>,), (Expr<PackageVersionAssetRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageVersionAssetRow.package] and [PackageVersionRow.version] = [PackageVersionAssetRow.version].
  Query<(Expr<PackageVersionRow?>, Expr<PackageVersionAssetRow>)>
  usingParent() => on(
    (a, b) =>
        a.package.equalsUnlessNull(b.package) &
        a.version.equalsUnlessNull(b.version),
  );
}

extension InnerJoinPackageVersionRowPackageRowExt
    on InnerJoin<(Expr<PackageVersionRow>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageRow.name].
  Query<(Expr<PackageVersionRow>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension LeftJoinPackageVersionRowPackageRowExt
    on LeftJoin<(Expr<PackageVersionRow>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageRow.name].
  Query<(Expr<PackageVersionRow>, Expr<PackageRow?>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

extension RightJoinPackageVersionRowPackageRowExt
    on RightJoin<(Expr<PackageVersionRow>,), (Expr<PackageRow>,)> {
  /// Join using the `packageRow` _foreign key_.
  ///
  /// This will match rows where [PackageVersionRow.package] = [PackageRow.name].
  Query<(Expr<PackageVersionRow?>, Expr<PackageRow>)> usingPackageRow() =>
      on((a, b) => b.name.equalsUnlessNull(a.package));
}

/// `Table<PackageVersionRow>` conflict targets for use with `.onConflict`.
enum PackageVersionRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `package`, `version`.
  primaryKey(['package', 'version']);

  const PackageVersionRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageVersionRowExt on Insert<PackageVersionRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageVersionRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageVersionRow> onConflict(
    PackageVersionRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageVersionRowExt
    on InsertOnConflict<PackageVersionRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageVersionRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageVersionRow> update(
    UpdateSet<PackageVersionRow> Function(
      Expr<PackageVersionRow> packageVersionRow,
      Expr<PackageVersionRow> excluded,
      UpdateSet<PackageVersionRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> createdAt,
        Expr<Uint8List?> sha256,
        Expr<JsonValue> pubspecJson,
        Expr<JsonValue> librariesJson,
        Expr<String> uploader,
        Expr<String?> publisherId,
        Expr<bool> isRetracted,
        Expr<DateTime?> retractedAt,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageVersionRow>(
    this,
    (packageVersionRow, excluded) => updateBuilder(
      packageVersionRow,
      excluded,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? createdAt,
        Expr<Uint8List?>? sha256,
        Expr<JsonValue>? pubspecJson,
        Expr<JsonValue>? librariesJson,
        Expr<String>? uploader,
        Expr<String?>? publisherId,
        Expr<bool>? isRetracted,
        Expr<DateTime?>? retractedAt,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionRow>([
        package,
        version,
        createdAt,
        sha256,
        pubspecJson,
        librariesJson,
        uploader,
        publisherId,
        isRetracted,
        retractedAt,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
      ]),
    ),
  );
}

extension InsertSinglePackageVersionRowExt on InsertSingle<PackageVersionRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageVersionRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageVersionRow> onConflict(
    PackageVersionRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageVersionRowExt
    on InsertOnConflictSingle<PackageVersionRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageVersionRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageVersionRow> update(
    UpdateSet<PackageVersionRow> Function(
      Expr<PackageVersionRow> packageVersionRow,
      Expr<PackageVersionRow> excluded,
      UpdateSet<PackageVersionRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> createdAt,
        Expr<Uint8List?> sha256,
        Expr<JsonValue> pubspecJson,
        Expr<JsonValue> librariesJson,
        Expr<String> uploader,
        Expr<String?> publisherId,
        Expr<bool> isRetracted,
        Expr<DateTime?> retractedAt,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
        Expr<bool> isAdminDeleted,
        Expr<DateTime?> adminDeletedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageVersionRow>(
    this,
    (packageVersionRow, excluded) => updateBuilder(
      packageVersionRow,
      excluded,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? createdAt,
        Expr<Uint8List?>? sha256,
        Expr<JsonValue>? pubspecJson,
        Expr<JsonValue>? librariesJson,
        Expr<String>? uploader,
        Expr<String?>? publisherId,
        Expr<bool>? isRetracted,
        Expr<DateTime?>? retractedAt,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
        Expr<bool>? isAdminDeleted,
        Expr<DateTime?>? adminDeletedAt,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionRow>([
        package,
        version,
        createdAt,
        sha256,
        pubspecJson,
        librariesJson,
        uploader,
        publisherId,
        isRetracted,
        retractedAt,
        isModerated,
        moderatedAt,
        isAdminDeleted,
        adminDeletedAt,
      ]),
    ),
  );
}

final class _$PackageVersionAssetRow extends PackageVersionAssetRow {
  _$PackageVersionAssetRow._(
    this.package,
    this.version,
    this.kind,
    this.updatedAt,
    this.path,
    this.textContent,
  );

  @override
  final String package;

  @override
  final String version;

  @override
  final String kind;

  @override
  final DateTime updatedAt;

  @override
  final String path;

  @override
  final String textContent;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_version_assets',
    columns: <String>[
      'package',
      'version',
      'kind',
      'updated_at',
      'path',
      'text_content',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['package', 'version', 'kind'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'parent',
        columns: ['package', 'version'],
        referencedTable: 'package_versions',
        referencedColumns: ['package', 'version'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [],
    readRow: _$PackageVersionAssetRow._$fromDatabase,
  );

  static PackageVersionAssetRow? _$fromDatabase(RowReader row) {
    final package = row.readString();
    final version = row.readString();
    final kind = row.readString();
    final updatedAt = row.readDateTime();
    final path = row.readString();
    final textContent = row.readString();
    if (package == null &&
        version == null &&
        kind == null &&
        updatedAt == null &&
        path == null &&
        textContent == null) {
      return null;
    }
    return _$PackageVersionAssetRow._(
      package!,
      version!,
      kind!,
      updatedAt!,
      path!,
      textContent!,
    );
  }

  @override
  String toString() =>
      'PackageVersionAssetRow(package: "$package", version: "$version", kind: "$kind", updatedAt: "$updatedAt", path: "$path", textContent: "$textContent")';
}

/// Extension methods for table defined in [PackageVersionAssetRow].
extension TablePackageVersionAssetRowExt on Table<PackageVersionAssetRow> {
  /// Insert row into the `packageVersionAssets` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageVersionAssetRow> insert({
    required Expr<String> package,
    required Expr<String> version,
    required Expr<String> kind,
    required Expr<DateTime> updatedAt,
    required Expr<String> path,
    required Expr<String> textContent,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [package, version, kind, updatedAt, path, textContent],
  );

  /// Insert row into the `packageVersionAssets` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `updatedAt`, `path`, `textContent`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageVersionAssetRow> upsert({
    required Expr<String> package,
    required Expr<String> version,
    required Expr<String> kind,
    required Expr<DateTime> updatedAt,
    required Expr<String> path,
    required Expr<String> textContent,
  }) =>
      insert(
            package: package,
            version: version,
            kind: kind,
            updatedAt: updatedAt,
            path: path,
            textContent: textContent,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              updatedAt: excluded.updatedAt,
              path: excluded.path,
              textContent: excluded.textContent,
            ),
          );

  /// Insert row into the `packageVersionAssets` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageVersionAssetRow> insertValue({
    required String package,
    required String version,
    required String kind,
    required DateTime updatedAt,
    required String path,
    required String textContent,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      package.asExpr,
      version.asExpr,
      kind.asExpr,
      updatedAt.asExpr,
      path.asExpr,
      textContent.asExpr,
    ],
  );

  /// Insert row into the `packageVersionAssets` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `updatedAt`, `path`, `textContent`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageVersionAssetRow> upsertValue({
    required String package,
    required String version,
    required String kind,
    required DateTime updatedAt,
    required String path,
    required String textContent,
  }) =>
      insertValue(
            package: package,
            version: version,
            kind: kind,
            updatedAt: updatedAt,
            path: path,
            textContent: textContent,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              updatedAt: excluded.updatedAt,
              path: excluded.path,
              textContent: excluded.textContent,
            ),
          );

  /// Bulk insert rows into the `packageVersionAssets` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageVersionAssetRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) package,
    required String Function(T row) version,
    required String Function(T row) kind,
    required DateTime Function(T row) updatedAt,
    required String Function(T row) path,
    required String Function(T row) textContent,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [package, version, kind, updatedAt, path, textContent],
  );

  /// Delete a single row from the `packageVersionAssets` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageVersionAssetRow> delete(
    String package,
    String version,
    String kind,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(package, version, kind),
    _$PackageVersionAssetRow._$table,
  );
}

/// Extension methods for building queries against the `packageVersionAssets` table.
extension QueryPackageVersionAssetRowExt
    on Query<(Expr<PackageVersionAssetRow>,)> {
  /// Lookup a single row in `packageVersionAssets` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageVersionAssetRow>,)> byKey(
    String package,
    String version,
    String kind,
  ) => where(
    (packageVersionAssetRow) =>
        packageVersionAssetRow.package.equalsValue(package) &
        packageVersionAssetRow.version.equalsValue(version) &
        packageVersionAssetRow.kind.equalsValue(kind),
  ).first;

  /// Update all rows in the `packageVersionAssets` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageVersionAssetRow> update(
    UpdateSet<PackageVersionAssetRow> Function(
      Expr<PackageVersionAssetRow> packageVersionAssetRow,
      UpdateSet<PackageVersionAssetRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<String> kind,
        Expr<DateTime> updatedAt,
        Expr<String> path,
        Expr<String> textContent,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageVersionAssetRow>(
    this,
    _$PackageVersionAssetRow._$table,
    (packageVersionAssetRow) => updateBuilder(
      packageVersionAssetRow,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<String>? kind,
        Expr<DateTime>? updatedAt,
        Expr<String>? path,
        Expr<String>? textContent,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionAssetRow>([
        package,
        version,
        kind,
        updatedAt,
        path,
        textContent,
      ]),
    ),
  );

  /// Delete all rows in the `packageVersionAssets` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageVersionAssetRow> delete() =>
      $ForGeneratedCode.delete(this, _$PackageVersionAssetRow._$table);
}

/// Extension methods for building point queries against the `packageVersionAssets` table.
extension QuerySinglePackageVersionAssetRowExt
    on QuerySingle<(Expr<PackageVersionAssetRow>,)> {
  /// Update the row (if any) in the `packageVersionAssets` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageVersionAssetRow> update(
    UpdateSet<PackageVersionAssetRow> Function(
      Expr<PackageVersionAssetRow> packageVersionAssetRow,
      UpdateSet<PackageVersionAssetRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<String> kind,
        Expr<DateTime> updatedAt,
        Expr<String> path,
        Expr<String> textContent,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageVersionAssetRow>(
    this,
    _$PackageVersionAssetRow._$table,
    (packageVersionAssetRow) => updateBuilder(
      packageVersionAssetRow,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<String>? kind,
        Expr<DateTime>? updatedAt,
        Expr<String>? path,
        Expr<String>? textContent,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionAssetRow>([
        package,
        version,
        kind,
        updatedAt,
        path,
        textContent,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packageVersionAssets` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageVersionAssetRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageVersionAssetRow._$table);
}

/// Extension methods for expressions on a row in the `packageVersionAssets` table.
extension ExpressionPackageVersionAssetRowExt on Expr<PackageVersionAssetRow> {
  Expr<String> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get version =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// One of the `AssetKind` values.
  Expr<String> get kind =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  Expr<String> get path =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String> get textContent =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `packageVersions` referenced in
  /// [package], [version].
  ///
  /// The gets the row from table `packageVersions` where
  /// [PackageVersionRow.package], [PackageVersionRow.version]
  /// is equal to [package], [version].
  Expr<PackageVersionRow> get parent => $ForGeneratedCode
      .subqueryTable(_$PackageVersionRow._$table)
      .where(
        (r) =>
            r.package.equalsUnlessNull(package) &
            r.version.equalsUnlessNull(version),
      )
      .first
      .asNotNull();
}

extension ExpressionNullablePackageVersionAssetRowExt
    on Expr<PackageVersionAssetRow?> {
  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get version =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// One of the `AssetKind` values.
  Expr<String?> get kind =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  Expr<String?> get path =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  Expr<String?> get textContent =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `packageVersions` referenced in
  /// [package], [version].
  ///
  /// The gets the row from table `packageVersions` where
  /// [PackageVersionRow.package], [PackageVersionRow.version]
  /// is equal to [package], [version], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PackageVersionRow?> get parent => $ForGeneratedCode
      .subqueryTable(_$PackageVersionRow._$table)
      .where(
        (r) =>
            r.package.equalsUnlessNull(package) &
            r.version.equalsUnlessNull(version),
      )
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() =>
      package.isNotNull() & version.isNotNull() & kind.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPackageVersionAssetRowPackageVersionRowExt
    on InnerJoin<(Expr<PackageVersionAssetRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionAssetRow.package] = [PackageVersionRow.package] and [PackageVersionAssetRow.version] = [PackageVersionRow.version].
  Query<(Expr<PackageVersionAssetRow>, Expr<PackageVersionRow>)>
  usingParent() => on(
    (a, b) =>
        b.package.equalsUnlessNull(a.package) &
        b.version.equalsUnlessNull(a.version),
  );
}

extension LeftJoinPackageVersionAssetRowPackageVersionRowExt
    on LeftJoin<(Expr<PackageVersionAssetRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionAssetRow.package] = [PackageVersionRow.package] and [PackageVersionAssetRow.version] = [PackageVersionRow.version].
  Query<(Expr<PackageVersionAssetRow>, Expr<PackageVersionRow?>)>
  usingParent() => on(
    (a, b) =>
        b.package.equalsUnlessNull(a.package) &
        b.version.equalsUnlessNull(a.version),
  );
}

extension RightJoinPackageVersionAssetRowPackageVersionRowExt
    on RightJoin<(Expr<PackageVersionAssetRow>,), (Expr<PackageVersionRow>,)> {
  /// Join using the `parent` _foreign key_.
  ///
  /// This will match rows where [PackageVersionAssetRow.package] = [PackageVersionRow.package] and [PackageVersionAssetRow.version] = [PackageVersionRow.version].
  Query<(Expr<PackageVersionAssetRow?>, Expr<PackageVersionRow>)>
  usingParent() => on(
    (a, b) =>
        b.package.equalsUnlessNull(a.package) &
        b.version.equalsUnlessNull(a.version),
  );
}

/// `Table<PackageVersionAssetRow>` conflict targets for use with `.onConflict`.
enum PackageVersionAssetRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `package`, `version`, `kind`.
  primaryKey(['package', 'version', 'kind']);

  const PackageVersionAssetRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageVersionAssetRowExt on Insert<PackageVersionAssetRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageVersionAssetRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageVersionAssetRow> onConflict(
    PackageVersionAssetRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageVersionAssetRowExt
    on InsertOnConflict<PackageVersionAssetRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageVersionAssetRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageVersionAssetRow> update(
    UpdateSet<PackageVersionAssetRow> Function(
      Expr<PackageVersionAssetRow> packageVersionAssetRow,
      Expr<PackageVersionAssetRow> excluded,
      UpdateSet<PackageVersionAssetRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<String> kind,
        Expr<DateTime> updatedAt,
        Expr<String> path,
        Expr<String> textContent,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageVersionAssetRow>(
    this,
    (packageVersionAssetRow, excluded) => updateBuilder(
      packageVersionAssetRow,
      excluded,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<String>? kind,
        Expr<DateTime>? updatedAt,
        Expr<String>? path,
        Expr<String>? textContent,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionAssetRow>([
        package,
        version,
        kind,
        updatedAt,
        path,
        textContent,
      ]),
    ),
  );
}

extension InsertSinglePackageVersionAssetRowExt
    on InsertSingle<PackageVersionAssetRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageVersionAssetRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageVersionAssetRow> onConflict(
    PackageVersionAssetRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageVersionAssetRowExt
    on InsertOnConflictSingle<PackageVersionAssetRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageVersionAssetRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageVersionAssetRow> update(
    UpdateSet<PackageVersionAssetRow> Function(
      Expr<PackageVersionAssetRow> packageVersionAssetRow,
      Expr<PackageVersionAssetRow> excluded,
      UpdateSet<PackageVersionAssetRow> Function({
        Expr<String> package,
        Expr<String> version,
        Expr<String> kind,
        Expr<DateTime> updatedAt,
        Expr<String> path,
        Expr<String> textContent,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageVersionAssetRow>(
    this,
    (packageVersionAssetRow, excluded) => updateBuilder(
      packageVersionAssetRow,
      excluded,
      ({
        Expr<String>? package,
        Expr<String>? version,
        Expr<String>? kind,
        Expr<DateTime>? updatedAt,
        Expr<String>? path,
        Expr<String>? textContent,
      }) => $ForGeneratedCode.buildUpdate<PackageVersionAssetRow>([
        package,
        version,
        kind,
        updatedAt,
        path,
        textContent,
      ]),
    ),
  );
}

final class _$PackageTombstone extends PackageTombstone {
  _$PackageTombstone._(
    this.name,
    this.moderatedAt,
    this.publisherId,
    this.uploadersJson,
    this.versionsJson,
  );

  @override
  final String name;

  @override
  final DateTime moderatedAt;

  @override
  final String? publisherId;

  @override
  final JsonValue uploadersJson;

  @override
  final JsonValue versionsJson;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_tombstones',
    columns: <String>[
      'name',
      'moderated_at',
      'publisher_id',
      'uploaders_json',
      'versions_json',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['name'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$PackageTombstone._$fromDatabase,
  );

  static PackageTombstone? _$fromDatabase(RowReader row) {
    final name = row.readString();
    final moderatedAt = row.readDateTime();
    final publisherId = row.readString();
    final uploadersJson = row.readJsonValue();
    final versionsJson = row.readJsonValue();
    if (name == null &&
        moderatedAt == null &&
        publisherId == null &&
        uploadersJson == null &&
        versionsJson == null) {
      return null;
    }
    return _$PackageTombstone._(
      name!,
      moderatedAt!,
      publisherId,
      uploadersJson!,
      versionsJson!,
    );
  }

  @override
  String toString() =>
      'PackageTombstone(name: "$name", moderatedAt: "$moderatedAt", publisherId: "$publisherId", uploadersJson: "$uploadersJson", versionsJson: "$versionsJson")';
}

/// Extension methods for table defined in [PackageTombstone].
extension TablePackageTombstoneExt on Table<PackageTombstone> {
  /// Insert row into the `packageTombstones` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageTombstone> insert({
    required Expr<String> name,
    required Expr<DateTime> moderatedAt,
    Expr<String?>? publisherId,
    required Expr<JsonValue> uploadersJson,
    required Expr<JsonValue> versionsJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [name, moderatedAt, publisherId, uploadersJson, versionsJson],
  );

  /// Insert row into the `packageTombstones` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `moderatedAt`, `publisherId`, `uploadersJson`, `versionsJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageTombstone> upsert({
    required Expr<String> name,
    required Expr<DateTime> moderatedAt,
    Expr<String?>? publisherId,
    required Expr<JsonValue> uploadersJson,
    required Expr<JsonValue> versionsJson,
  }) =>
      insert(
            name: name,
            moderatedAt: moderatedAt,
            publisherId: publisherId,
            uploadersJson: uploadersJson,
            versionsJson: versionsJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              moderatedAt: excluded.moderatedAt,
              publisherId: excluded.publisherId,
              uploadersJson: excluded.uploadersJson,
              versionsJson: excluded.versionsJson,
            ),
          );

  /// Insert row into the `packageTombstones` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageTombstone> insertValue({
    required String name,
    required DateTime moderatedAt,
    String? publisherId,
    required JsonValue uploadersJson,
    required JsonValue versionsJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      name.asExpr,
      moderatedAt.asExpr,
      publisherId.asExpr,
      uploadersJson.asExpr,
      versionsJson.asExpr,
    ],
  );

  /// Insert row into the `packageTombstones` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `moderatedAt`, `publisherId`, `uploadersJson`, `versionsJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageTombstone> upsertValue({
    required String name,
    required DateTime moderatedAt,
    String? publisherId,
    required JsonValue uploadersJson,
    required JsonValue versionsJson,
  }) =>
      insertValue(
            name: name,
            moderatedAt: moderatedAt,
            publisherId: publisherId,
            uploadersJson: uploadersJson,
            versionsJson: versionsJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              moderatedAt: excluded.moderatedAt,
              publisherId: excluded.publisherId,
              uploadersJson: excluded.uploadersJson,
              versionsJson: excluded.versionsJson,
            ),
          );

  /// Bulk insert rows into the `packageTombstones` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageTombstone> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) name,
    required DateTime Function(T row) moderatedAt,
    String? Function(T row)? publisherId,
    required JsonValue Function(T row) uploadersJson,
    required JsonValue Function(T row) versionsJson,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [name, moderatedAt, publisherId, uploadersJson, versionsJson],
  );

  /// Delete a single row from the `packageTombstones` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageTombstone> delete(String name) =>
      $ForGeneratedCode.deleteSingle(byKey(name), _$PackageTombstone._$table);
}

/// Extension methods for building queries against the `packageTombstones` table.
extension QueryPackageTombstoneExt on Query<(Expr<PackageTombstone>,)> {
  /// Lookup a single row in `packageTombstones` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageTombstone>,)> byKey(String name) => where(
    (packageTombstone) => packageTombstone.name.equalsValue(name),
  ).first;

  /// Update all rows in the `packageTombstones` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageTombstone> update(
    UpdateSet<PackageTombstone> Function(
      Expr<PackageTombstone> packageTombstone,
      UpdateSet<PackageTombstone> Function({
        Expr<String> name,
        Expr<DateTime> moderatedAt,
        Expr<String?> publisherId,
        Expr<JsonValue> uploadersJson,
        Expr<JsonValue> versionsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageTombstone>(
    this,
    _$PackageTombstone._$table,
    (packageTombstone) => updateBuilder(
      packageTombstone,
      ({
        Expr<String>? name,
        Expr<DateTime>? moderatedAt,
        Expr<String?>? publisherId,
        Expr<JsonValue>? uploadersJson,
        Expr<JsonValue>? versionsJson,
      }) => $ForGeneratedCode.buildUpdate<PackageTombstone>([
        name,
        moderatedAt,
        publisherId,
        uploadersJson,
        versionsJson,
      ]),
    ),
  );

  /// Delete all rows in the `packageTombstones` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageTombstone> delete() =>
      $ForGeneratedCode.delete(this, _$PackageTombstone._$table);
}

/// Extension methods for building point queries against the `packageTombstones` table.
extension QuerySinglePackageTombstoneExt
    on QuerySingle<(Expr<PackageTombstone>,)> {
  /// Update the row (if any) in the `packageTombstones` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageTombstone> update(
    UpdateSet<PackageTombstone> Function(
      Expr<PackageTombstone> packageTombstone,
      UpdateSet<PackageTombstone> Function({
        Expr<String> name,
        Expr<DateTime> moderatedAt,
        Expr<String?> publisherId,
        Expr<JsonValue> uploadersJson,
        Expr<JsonValue> versionsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageTombstone>(
    this,
    _$PackageTombstone._$table,
    (packageTombstone) => updateBuilder(
      packageTombstone,
      ({
        Expr<String>? name,
        Expr<DateTime>? moderatedAt,
        Expr<String?>? publisherId,
        Expr<JsonValue>? uploadersJson,
        Expr<JsonValue>? versionsJson,
      }) => $ForGeneratedCode.buildUpdate<PackageTombstone>([
        name,
        moderatedAt,
        publisherId,
        uploadersJson,
        versionsJson,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packageTombstones` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageTombstone> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageTombstone._$table);
}

/// Extension methods for expressions on a row in the `packageTombstones` table.
extension ExpressionPackageTombstoneExt on Expr<PackageTombstone> {
  Expr<String> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get moderatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The previous publisher id (null, if the package did not have a publisher).
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// List of `User.userId` of previous uploaders.
  Expr<JsonValue> get uploadersJson =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.jsonValue);

  /// List of previous versions.
  Expr<JsonValue> get versionsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);
}

extension ExpressionNullablePackageTombstoneExt on Expr<PackageTombstone?> {
  Expr<String?> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// The previous publisher id (null, if the package did not have a publisher).
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// List of `User.userId` of previous uploaders.
  Expr<JsonValue?> get uploadersJson =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.jsonValue);

  /// List of previous versions.
  Expr<JsonValue?> get versionsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => name.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<PackageTombstone>` conflict targets for use with `.onConflict`.
enum PackageTombstoneConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `name`.
  primaryKey(['name']);

  const PackageTombstoneConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageTombstoneExt on Insert<PackageTombstone> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageTombstone, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageTombstone> onConflict(
    PackageTombstoneConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageTombstoneExt
    on InsertOnConflict<PackageTombstone> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageTombstone` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageTombstone> update(
    UpdateSet<PackageTombstone> Function(
      Expr<PackageTombstone> packageTombstone,
      Expr<PackageTombstone> excluded,
      UpdateSet<PackageTombstone> Function({
        Expr<String> name,
        Expr<DateTime> moderatedAt,
        Expr<String?> publisherId,
        Expr<JsonValue> uploadersJson,
        Expr<JsonValue> versionsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageTombstone>(
    this,
    (packageTombstone, excluded) => updateBuilder(
      packageTombstone,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? moderatedAt,
        Expr<String?>? publisherId,
        Expr<JsonValue>? uploadersJson,
        Expr<JsonValue>? versionsJson,
      }) => $ForGeneratedCode.buildUpdate<PackageTombstone>([
        name,
        moderatedAt,
        publisherId,
        uploadersJson,
        versionsJson,
      ]),
    ),
  );
}

extension InsertSinglePackageTombstoneExt on InsertSingle<PackageTombstone> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageTombstone, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageTombstone> onConflict(
    PackageTombstoneConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageTombstoneExt
    on InsertOnConflictSingle<PackageTombstone> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageTombstone` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageTombstone> update(
    UpdateSet<PackageTombstone> Function(
      Expr<PackageTombstone> packageTombstone,
      Expr<PackageTombstone> excluded,
      UpdateSet<PackageTombstone> Function({
        Expr<String> name,
        Expr<DateTime> moderatedAt,
        Expr<String?> publisherId,
        Expr<JsonValue> uploadersJson,
        Expr<JsonValue> versionsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageTombstone>(
    this,
    (packageTombstone, excluded) => updateBuilder(
      packageTombstone,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? moderatedAt,
        Expr<String?>? publisherId,
        Expr<JsonValue>? uploadersJson,
        Expr<JsonValue>? versionsJson,
      }) => $ForGeneratedCode.buildUpdate<PackageTombstone>([
        name,
        moderatedAt,
        publisherId,
        uploadersJson,
        versionsJson,
      ]),
    ),
  );
}

final class _$PackageDeletionRequest extends PackageDeletionRequest {
  _$PackageDeletionRequest._(
    this.id,
    this.package,
    this.requestedByUserId,
    this.versionsJson,
    this.snapshotVersionsJson,
    this.reasonCategory,
    this.status,
    this.createdAt,
    this.resolvedAt,
    this.resolvedBy,
    this.expiresAt,
  );

  @override
  final String id;

  @override
  final String package;

  @override
  final String requestedByUserId;

  @override
  final JsonValue? versionsJson;

  @override
  final JsonValue snapshotVersionsJson;

  @override
  final String reasonCategory;

  @override
  final String status;

  @override
  final DateTime createdAt;

  @override
  final DateTime? resolvedAt;

  @override
  final String? resolvedBy;

  @override
  final DateTime expiresAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'package_deletion_requests',
    columns: <String>[
      'id',
      'package',
      'requested_by_user_id',
      'versions_json',
      'snapshot_versions_json',
      'reason_category',
      'status',
      'created_at',
      'resolved_at',
      'resolved_by',
      'expires_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['package'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['requested_by_user_id'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['status'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['expires_at'],
      ),
    ],
    readRow: _$PackageDeletionRequest._$fromDatabase,
  );

  static PackageDeletionRequest? _$fromDatabase(RowReader row) {
    final id = row.readString();
    final package = row.readString();
    final requestedByUserId = row.readString();
    final versionsJson = row.readJsonValue();
    final snapshotVersionsJson = row.readJsonValue();
    final reasonCategory = row.readString();
    final status = row.readString();
    final createdAt = row.readDateTime();
    final resolvedAt = row.readDateTime();
    final resolvedBy = row.readString();
    final expiresAt = row.readDateTime();
    if (id == null &&
        package == null &&
        requestedByUserId == null &&
        versionsJson == null &&
        snapshotVersionsJson == null &&
        reasonCategory == null &&
        status == null &&
        createdAt == null &&
        resolvedAt == null &&
        resolvedBy == null &&
        expiresAt == null) {
      return null;
    }
    return _$PackageDeletionRequest._(
      id!,
      package!,
      requestedByUserId!,
      versionsJson,
      snapshotVersionsJson!,
      reasonCategory!,
      status!,
      createdAt!,
      resolvedAt,
      resolvedBy,
      expiresAt!,
    );
  }

  @override
  String toString() =>
      'PackageDeletionRequest(id: "$id", package: "$package", requestedByUserId: "$requestedByUserId", versionsJson: "$versionsJson", snapshotVersionsJson: "$snapshotVersionsJson", reasonCategory: "$reasonCategory", status: "$status", createdAt: "$createdAt", resolvedAt: "$resolvedAt", resolvedBy: "$resolvedBy", expiresAt: "$expiresAt")';
}

/// Extension methods for table defined in [PackageDeletionRequest].
extension TablePackageDeletionRequestExt on Table<PackageDeletionRequest> {
  /// Insert row into the `packageDeletionRequests` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageDeletionRequest> insert({
    required Expr<String> id,
    required Expr<String> package,
    required Expr<String> requestedByUserId,
    Expr<JsonValue?>? versionsJson,
    required Expr<JsonValue> snapshotVersionsJson,
    required Expr<String> reasonCategory,
    required Expr<String> status,
    required Expr<DateTime> createdAt,
    Expr<DateTime?>? resolvedAt,
    Expr<String?>? resolvedBy,
    required Expr<DateTime> expiresAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id,
      package,
      requestedByUserId,
      versionsJson,
      snapshotVersionsJson,
      reasonCategory,
      status,
      createdAt,
      resolvedAt,
      resolvedBy,
      expiresAt,
    ],
  );

  /// Insert row into the `packageDeletionRequests` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `package`, `requestedByUserId`, `versionsJson`, `snapshotVersionsJson`, `reasonCategory`, `status`, `createdAt`, `resolvedAt`, `resolvedBy`, `expiresAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageDeletionRequest> upsert({
    required Expr<String> id,
    required Expr<String> package,
    required Expr<String> requestedByUserId,
    Expr<JsonValue?>? versionsJson,
    required Expr<JsonValue> snapshotVersionsJson,
    required Expr<String> reasonCategory,
    required Expr<String> status,
    required Expr<DateTime> createdAt,
    Expr<DateTime?>? resolvedAt,
    Expr<String?>? resolvedBy,
    required Expr<DateTime> expiresAt,
  }) =>
      insert(
            id: id,
            package: package,
            requestedByUserId: requestedByUserId,
            versionsJson: versionsJson,
            snapshotVersionsJson: snapshotVersionsJson,
            reasonCategory: reasonCategory,
            status: status,
            createdAt: createdAt,
            resolvedAt: resolvedAt,
            resolvedBy: resolvedBy,
            expiresAt: expiresAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              package: excluded.package,
              requestedByUserId: excluded.requestedByUserId,
              versionsJson: excluded.versionsJson,
              snapshotVersionsJson: excluded.snapshotVersionsJson,
              reasonCategory: excluded.reasonCategory,
              status: excluded.status,
              createdAt: excluded.createdAt,
              resolvedAt: excluded.resolvedAt,
              resolvedBy: excluded.resolvedBy,
              expiresAt: excluded.expiresAt,
            ),
          );

  /// Insert row into the `packageDeletionRequests` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PackageDeletionRequest> insertValue({
    required String id,
    required String package,
    required String requestedByUserId,
    JsonValue? versionsJson,
    required JsonValue snapshotVersionsJson,
    required String reasonCategory,
    required String status,
    required DateTime createdAt,
    DateTime? resolvedAt,
    String? resolvedBy,
    required DateTime expiresAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      id.asExpr,
      package.asExpr,
      requestedByUserId.asExpr,
      versionsJson.asExpr,
      snapshotVersionsJson.asExpr,
      reasonCategory.asExpr,
      status.asExpr,
      createdAt.asExpr,
      resolvedAt.asExpr,
      resolvedBy.asExpr,
      expiresAt.asExpr,
    ],
  );

  /// Insert row into the `packageDeletionRequests` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `package`, `requestedByUserId`, `versionsJson`, `snapshotVersionsJson`, `reasonCategory`, `status`, `createdAt`, `resolvedAt`, `resolvedBy`, `expiresAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PackageDeletionRequest> upsertValue({
    required String id,
    required String package,
    required String requestedByUserId,
    JsonValue? versionsJson,
    required JsonValue snapshotVersionsJson,
    required String reasonCategory,
    required String status,
    required DateTime createdAt,
    DateTime? resolvedAt,
    String? resolvedBy,
    required DateTime expiresAt,
  }) =>
      insertValue(
            id: id,
            package: package,
            requestedByUserId: requestedByUserId,
            versionsJson: versionsJson,
            snapshotVersionsJson: snapshotVersionsJson,
            reasonCategory: reasonCategory,
            status: status,
            createdAt: createdAt,
            resolvedAt: resolvedAt,
            resolvedBy: resolvedBy,
            expiresAt: expiresAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              package: excluded.package,
              requestedByUserId: excluded.requestedByUserId,
              versionsJson: excluded.versionsJson,
              snapshotVersionsJson: excluded.snapshotVersionsJson,
              reasonCategory: excluded.reasonCategory,
              status: excluded.status,
              createdAt: excluded.createdAt,
              resolvedAt: excluded.resolvedAt,
              resolvedBy: excluded.resolvedBy,
              expiresAt: excluded.expiresAt,
            ),
          );

  /// Bulk insert rows into the `packageDeletionRequests` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PackageDeletionRequest> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) id,
    required String Function(T row) package,
    required String Function(T row) requestedByUserId,
    JsonValue? Function(T row)? versionsJson,
    required JsonValue Function(T row) snapshotVersionsJson,
    required String Function(T row) reasonCategory,
    required String Function(T row) status,
    required DateTime Function(T row) createdAt,
    DateTime? Function(T row)? resolvedAt,
    String? Function(T row)? resolvedBy,
    required DateTime Function(T row) expiresAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      id,
      package,
      requestedByUserId,
      versionsJson,
      snapshotVersionsJson,
      reasonCategory,
      status,
      createdAt,
      resolvedAt,
      resolvedBy,
      expiresAt,
    ],
  );

  /// Delete a single row from the `packageDeletionRequests` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PackageDeletionRequest> delete(String id) => $ForGeneratedCode
      .deleteSingle(byKey(id), _$PackageDeletionRequest._$table);
}

/// Extension methods for building queries against the `packageDeletionRequests` table.
extension QueryPackageDeletionRequestExt
    on Query<(Expr<PackageDeletionRequest>,)> {
  /// Lookup a single row in `packageDeletionRequests` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PackageDeletionRequest>,)> byKey(String id) => where(
    (packageDeletionRequest) => packageDeletionRequest.id.equalsValue(id),
  ).first;

  /// Update all rows in the `packageDeletionRequests` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PackageDeletionRequest> update(
    UpdateSet<PackageDeletionRequest> Function(
      Expr<PackageDeletionRequest> packageDeletionRequest,
      UpdateSet<PackageDeletionRequest> Function({
        Expr<String> id,
        Expr<String> package,
        Expr<String> requestedByUserId,
        Expr<JsonValue?> versionsJson,
        Expr<JsonValue> snapshotVersionsJson,
        Expr<String> reasonCategory,
        Expr<String> status,
        Expr<DateTime> createdAt,
        Expr<DateTime?> resolvedAt,
        Expr<String?> resolvedBy,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PackageDeletionRequest>(
    this,
    _$PackageDeletionRequest._$table,
    (packageDeletionRequest) => updateBuilder(
      packageDeletionRequest,
      ({
        Expr<String>? id,
        Expr<String>? package,
        Expr<String>? requestedByUserId,
        Expr<JsonValue?>? versionsJson,
        Expr<JsonValue>? snapshotVersionsJson,
        Expr<String>? reasonCategory,
        Expr<String>? status,
        Expr<DateTime>? createdAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String?>? resolvedBy,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<PackageDeletionRequest>([
        id,
        package,
        requestedByUserId,
        versionsJson,
        snapshotVersionsJson,
        reasonCategory,
        status,
        createdAt,
        resolvedAt,
        resolvedBy,
        expiresAt,
      ]),
    ),
  );

  /// Delete all rows in the `packageDeletionRequests` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PackageDeletionRequest> delete() =>
      $ForGeneratedCode.delete(this, _$PackageDeletionRequest._$table);
}

/// Extension methods for building point queries against the `packageDeletionRequests` table.
extension QuerySinglePackageDeletionRequestExt
    on QuerySingle<(Expr<PackageDeletionRequest>,)> {
  /// Update the row (if any) in the `packageDeletionRequests` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PackageDeletionRequest> update(
    UpdateSet<PackageDeletionRequest> Function(
      Expr<PackageDeletionRequest> packageDeletionRequest,
      UpdateSet<PackageDeletionRequest> Function({
        Expr<String> id,
        Expr<String> package,
        Expr<String> requestedByUserId,
        Expr<JsonValue?> versionsJson,
        Expr<JsonValue> snapshotVersionsJson,
        Expr<String> reasonCategory,
        Expr<String> status,
        Expr<DateTime> createdAt,
        Expr<DateTime?> resolvedAt,
        Expr<String?> resolvedBy,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PackageDeletionRequest>(
    this,
    _$PackageDeletionRequest._$table,
    (packageDeletionRequest) => updateBuilder(
      packageDeletionRequest,
      ({
        Expr<String>? id,
        Expr<String>? package,
        Expr<String>? requestedByUserId,
        Expr<JsonValue?>? versionsJson,
        Expr<JsonValue>? snapshotVersionsJson,
        Expr<String>? reasonCategory,
        Expr<String>? status,
        Expr<DateTime>? createdAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String?>? resolvedBy,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<PackageDeletionRequest>([
        id,
        package,
        requestedByUserId,
        versionsJson,
        snapshotVersionsJson,
        reasonCategory,
        status,
        createdAt,
        resolvedAt,
        resolvedBy,
        expiresAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `packageDeletionRequests` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PackageDeletionRequest> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PackageDeletionRequest._$table);
}

/// Extension methods for expressions on a row in the `packageDeletionRequests` table.
extension ExpressionPackageDeletionRequestExt on Expr<PackageDeletionRequest> {
  /// UUIDv4 identifier, also used as the local part of the `Message-ID` header
  /// on the email sent to `support@pub.dev`.
  Expr<String> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The package name. Intentionally not a foreign key so records survive
  /// package removal until [expiresAt].
  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The `User.userId` of the package administrator who submitted the request.
  Expr<String> get requestedByUserId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// JSON array of canonical version strings to delete, or `null` when
  /// requesting deletion of the entire package.
  Expr<JsonValue?> get versionsJson =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.jsonValue);

  /// JSON array of all visible version strings when the request was submitted.
  Expr<JsonValue> get snapshotVersionsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// One of the `PackageDeletionReasonCategory` values.
  Expr<String> get reasonCategory =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// One of the `PackageDeletionRequestStatus` values.
  Expr<String> get status =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// When the request was submitted (UTC).
  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// When the request was fulfilled, rejected, or withdrawn (UTC).
  Expr<DateTime?> get resolvedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  /// The `User.userId` (on withdrawal) or service agent ID (on fulfillment or
  /// rejection) that resolved the request.
  Expr<String?> get resolvedBy =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  /// When the request expires and becomes eligible for cleanup (UTC).
  Expr<DateTime> get expiresAt =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.dateTime);
}

extension ExpressionNullablePackageDeletionRequestExt
    on Expr<PackageDeletionRequest?> {
  /// UUIDv4 identifier, also used as the local part of the `Message-ID` header
  /// on the email sent to `support@pub.dev`.
  Expr<String?> get id =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The package name. Intentionally not a foreign key so records survive
  /// package removal until [expiresAt].
  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// The `User.userId` of the package administrator who submitted the request.
  Expr<String?> get requestedByUserId =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// JSON array of canonical version strings to delete, or `null` when
  /// requesting deletion of the entire package.
  Expr<JsonValue?> get versionsJson =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.jsonValue);

  /// JSON array of all visible version strings when the request was submitted.
  Expr<JsonValue?> get snapshotVersionsJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// One of the `PackageDeletionReasonCategory` values.
  Expr<String?> get reasonCategory =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// One of the `PackageDeletionRequestStatus` values.
  Expr<String?> get status =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// When the request was submitted (UTC).
  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.dateTime);

  /// When the request was fulfilled, rejected, or withdrawn (UTC).
  Expr<DateTime?> get resolvedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  /// The `User.userId` (on withdrawal) or service agent ID (on fulfillment or
  /// rejection) that resolved the request.
  Expr<String?> get resolvedBy =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.text);

  /// When the request expires and becomes eligible for cleanup (UTC).
  Expr<DateTime?> get expiresAt =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.dateTime);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => id.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<PackageDeletionRequest>` conflict targets for use with `.onConflict`.
enum PackageDeletionRequestConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `id`.
  primaryKey(['id']);

  const PackageDeletionRequestConflict(this._fields);

  final List<String> _fields;
}

extension InsertPackageDeletionRequestExt on Insert<PackageDeletionRequest> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageDeletionRequest, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PackageDeletionRequest> onConflict(
    PackageDeletionRequestConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPackageDeletionRequestExt
    on InsertOnConflict<PackageDeletionRequest> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageDeletionRequest` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PackageDeletionRequest> update(
    UpdateSet<PackageDeletionRequest> Function(
      Expr<PackageDeletionRequest> packageDeletionRequest,
      Expr<PackageDeletionRequest> excluded,
      UpdateSet<PackageDeletionRequest> Function({
        Expr<String> id,
        Expr<String> package,
        Expr<String> requestedByUserId,
        Expr<JsonValue?> versionsJson,
        Expr<JsonValue> snapshotVersionsJson,
        Expr<String> reasonCategory,
        Expr<String> status,
        Expr<DateTime> createdAt,
        Expr<DateTime?> resolvedAt,
        Expr<String?> resolvedBy,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PackageDeletionRequest>(
    this,
    (packageDeletionRequest, excluded) => updateBuilder(
      packageDeletionRequest,
      excluded,
      ({
        Expr<String>? id,
        Expr<String>? package,
        Expr<String>? requestedByUserId,
        Expr<JsonValue?>? versionsJson,
        Expr<JsonValue>? snapshotVersionsJson,
        Expr<String>? reasonCategory,
        Expr<String>? status,
        Expr<DateTime>? createdAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String?>? resolvedBy,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<PackageDeletionRequest>([
        id,
        package,
        requestedByUserId,
        versionsJson,
        snapshotVersionsJson,
        reasonCategory,
        status,
        createdAt,
        resolvedAt,
        resolvedBy,
        expiresAt,
      ]),
    ),
  );
}

extension InsertSinglePackageDeletionRequestExt
    on InsertSingle<PackageDeletionRequest> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((packageDeletionRequest, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PackageDeletionRequest> onConflict(
    PackageDeletionRequestConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePackageDeletionRequestExt
    on InsertOnConflictSingle<PackageDeletionRequest> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `packageDeletionRequest` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PackageDeletionRequest> update(
    UpdateSet<PackageDeletionRequest> Function(
      Expr<PackageDeletionRequest> packageDeletionRequest,
      Expr<PackageDeletionRequest> excluded,
      UpdateSet<PackageDeletionRequest> Function({
        Expr<String> id,
        Expr<String> package,
        Expr<String> requestedByUserId,
        Expr<JsonValue?> versionsJson,
        Expr<JsonValue> snapshotVersionsJson,
        Expr<String> reasonCategory,
        Expr<String> status,
        Expr<DateTime> createdAt,
        Expr<DateTime?> resolvedAt,
        Expr<String?> resolvedBy,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PackageDeletionRequest>(
    this,
    (packageDeletionRequest, excluded) => updateBuilder(
      packageDeletionRequest,
      excluded,
      ({
        Expr<String>? id,
        Expr<String>? package,
        Expr<String>? requestedByUserId,
        Expr<JsonValue?>? versionsJson,
        Expr<JsonValue>? snapshotVersionsJson,
        Expr<String>? reasonCategory,
        Expr<String>? status,
        Expr<DateTime>? createdAt,
        Expr<DateTime?>? resolvedAt,
        Expr<String?>? resolvedBy,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<PackageDeletionRequest>([
        id,
        package,
        requestedByUserId,
        versionsJson,
        snapshotVersionsJson,
        reasonCategory,
        status,
        createdAt,
        resolvedAt,
        resolvedBy,
        expiresAt,
      ]),
    ),
  );
}

final class _$ReservedPackage extends ReservedPackage {
  _$ReservedPackage._(this.name, this.createdAt, this.emailsJson);

  @override
  final String name;

  @override
  final DateTime createdAt;

  @override
  final JsonValue emailsJson;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'reserved_packages',
    columns: <String>['name', 'created_at', 'emails_json'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['name'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$ReservedPackage._$fromDatabase,
  );

  static ReservedPackage? _$fromDatabase(RowReader row) {
    final name = row.readString();
    final createdAt = row.readDateTime();
    final emailsJson = row.readJsonValue();
    if (name == null && createdAt == null && emailsJson == null) {
      return null;
    }
    return _$ReservedPackage._(name!, createdAt!, emailsJson!);
  }

  @override
  String toString() =>
      'ReservedPackage(name: "$name", createdAt: "$createdAt", emailsJson: "$emailsJson")';
}

/// Extension methods for table defined in [ReservedPackage].
extension TableReservedPackageExt on Table<ReservedPackage> {
  /// Insert row into the `reservedPackages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ReservedPackage> insert({
    required Expr<String> name,
    required Expr<DateTime> createdAt,
    required Expr<JsonValue> emailsJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [name, createdAt, emailsJson],
  );

  /// Insert row into the `reservedPackages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `emailsJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ReservedPackage> upsert({
    required Expr<String> name,
    required Expr<DateTime> createdAt,
    required Expr<JsonValue> emailsJson,
  }) => insert(name: name, createdAt: createdAt, emailsJson: emailsJson)
      .onConflict(.primaryKey)
      .update(
        (_, excluded, set) =>
            set(createdAt: excluded.createdAt, emailsJson: excluded.emailsJson),
      );

  /// Insert row into the `reservedPackages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<ReservedPackage> insertValue({
    required String name,
    required DateTime createdAt,
    required JsonValue emailsJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [name.asExpr, createdAt.asExpr, emailsJson.asExpr],
  );

  /// Insert row into the `reservedPackages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `emailsJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<ReservedPackage> upsertValue({
    required String name,
    required DateTime createdAt,
    required JsonValue emailsJson,
  }) => insertValue(name: name, createdAt: createdAt, emailsJson: emailsJson)
      .onConflict(.primaryKey)
      .update(
        (_, excluded, set) =>
            set(createdAt: excluded.createdAt, emailsJson: excluded.emailsJson),
      );

  /// Bulk insert rows into the `reservedPackages` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<ReservedPackage> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) name,
    required DateTime Function(T row) createdAt,
    required JsonValue Function(T row) emailsJson,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [name, createdAt, emailsJson],
  );

  /// Delete a single row from the `reservedPackages` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<ReservedPackage> delete(String name) =>
      $ForGeneratedCode.deleteSingle(byKey(name), _$ReservedPackage._$table);
}

/// Extension methods for building queries against the `reservedPackages` table.
extension QueryReservedPackageExt on Query<(Expr<ReservedPackage>,)> {
  /// Lookup a single row in `reservedPackages` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<ReservedPackage>,)> byKey(String name) =>
      where((reservedPackage) => reservedPackage.name.equalsValue(name)).first;

  /// Update all rows in the `reservedPackages` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<ReservedPackage> update(
    UpdateSet<ReservedPackage> Function(
      Expr<ReservedPackage> reservedPackage,
      UpdateSet<ReservedPackage> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<JsonValue> emailsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<ReservedPackage>(
    this,
    _$ReservedPackage._$table,
    (reservedPackage) => updateBuilder(
      reservedPackage,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<JsonValue>? emailsJson,
      }) => $ForGeneratedCode.buildUpdate<ReservedPackage>([
        name,
        createdAt,
        emailsJson,
      ]),
    ),
  );

  /// Delete all rows in the `reservedPackages` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<ReservedPackage> delete() =>
      $ForGeneratedCode.delete(this, _$ReservedPackage._$table);
}

/// Extension methods for building point queries against the `reservedPackages` table.
extension QuerySingleReservedPackageExt
    on QuerySingle<(Expr<ReservedPackage>,)> {
  /// Update the row (if any) in the `reservedPackages` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<ReservedPackage> update(
    UpdateSet<ReservedPackage> Function(
      Expr<ReservedPackage> reservedPackage,
      UpdateSet<ReservedPackage> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<JsonValue> emailsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<ReservedPackage>(
    this,
    _$ReservedPackage._$table,
    (reservedPackage) => updateBuilder(
      reservedPackage,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<JsonValue>? emailsJson,
      }) => $ForGeneratedCode.buildUpdate<ReservedPackage>([
        name,
        createdAt,
        emailsJson,
      ]),
    ),
  );

  /// Delete the row (if any) in the `reservedPackages` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<ReservedPackage> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$ReservedPackage._$table);
}

/// Extension methods for expressions on a row in the `reservedPackages` table.
extension ExpressionReservedPackageExt on Expr<ReservedPackage> {
  Expr<String> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// List of email addresses that are allowed to claim this package name,
  /// on top of the `@google.com` addresses.
  Expr<JsonValue> get emailsJson =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.jsonValue);
}

extension ExpressionNullableReservedPackageExt on Expr<ReservedPackage?> {
  Expr<String?> get name =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// List of email addresses that are allowed to claim this package name,
  /// on top of the `@google.com` addresses.
  Expr<JsonValue?> get emailsJson =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.jsonValue);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => name.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<ReservedPackage>` conflict targets for use with `.onConflict`.
enum ReservedPackageConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `name`.
  primaryKey(['name']);

  const ReservedPackageConflict(this._fields);

  final List<String> _fields;
}

extension InsertReservedPackageExt on Insert<ReservedPackage> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((reservedPackage, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<ReservedPackage> onConflict(
    ReservedPackageConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictReservedPackageExt
    on InsertOnConflict<ReservedPackage> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `reservedPackage` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<ReservedPackage> update(
    UpdateSet<ReservedPackage> Function(
      Expr<ReservedPackage> reservedPackage,
      Expr<ReservedPackage> excluded,
      UpdateSet<ReservedPackage> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<JsonValue> emailsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<ReservedPackage>(
    this,
    (reservedPackage, excluded) => updateBuilder(
      reservedPackage,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<JsonValue>? emailsJson,
      }) => $ForGeneratedCode.buildUpdate<ReservedPackage>([
        name,
        createdAt,
        emailsJson,
      ]),
    ),
  );
}

extension InsertSingleReservedPackageExt on InsertSingle<ReservedPackage> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((reservedPackage, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<ReservedPackage> onConflict(
    ReservedPackageConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleReservedPackageExt
    on InsertOnConflictSingle<ReservedPackage> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `reservedPackage` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<ReservedPackage> update(
    UpdateSet<ReservedPackage> Function(
      Expr<ReservedPackage> reservedPackage,
      Expr<ReservedPackage> excluded,
      UpdateSet<ReservedPackage> Function({
        Expr<String> name,
        Expr<DateTime> createdAt,
        Expr<JsonValue> emailsJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<ReservedPackage>(
    this,
    (reservedPackage, excluded) => updateBuilder(
      reservedPackage,
      excluded,
      ({
        Expr<String>? name,
        Expr<DateTime>? createdAt,
        Expr<JsonValue>? emailsJson,
      }) => $ForGeneratedCode.buildUpdate<ReservedPackage>([
        name,
        createdAt,
        emailsJson,
      ]),
    ),
  );
}

final class _$DownloadCount extends DownloadCount {
  _$DownloadCount._(this.package, this.updatedAt, this.countDataJson);

  @override
  final String package;

  @override
  final DateTime updatedAt;

  @override
  final JsonValue countDataJson;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'download_counts',
    columns: <String>['package', 'updated_at', 'count_data_json'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['package'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$DownloadCount._$fromDatabase,
  );

  static DownloadCount? _$fromDatabase(RowReader row) {
    final package = row.readString();
    final updatedAt = row.readDateTime();
    final countDataJson = row.readJsonValue();
    if (package == null && updatedAt == null && countDataJson == null) {
      return null;
    }
    return _$DownloadCount._(package!, updatedAt!, countDataJson!);
  }

  @override
  String toString() =>
      'DownloadCount(package: "$package", updatedAt: "$updatedAt", countDataJson: "$countDataJson")';
}

/// Extension methods for table defined in [DownloadCount].
extension TableDownloadCountExt on Table<DownloadCount> {
  /// Insert row into the `downloadCounts` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<DownloadCount> insert({
    required Expr<String> package,
    required Expr<DateTime> updatedAt,
    required Expr<JsonValue> countDataJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [package, updatedAt, countDataJson],
  );

  /// Insert row into the `downloadCounts` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `updatedAt`, `countDataJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<DownloadCount> upsert({
    required Expr<String> package,
    required Expr<DateTime> updatedAt,
    required Expr<JsonValue> countDataJson,
  }) =>
      insert(
            package: package,
            updatedAt: updatedAt,
            countDataJson: countDataJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              updatedAt: excluded.updatedAt,
              countDataJson: excluded.countDataJson,
            ),
          );

  /// Insert row into the `downloadCounts` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<DownloadCount> insertValue({
    required String package,
    required DateTime updatedAt,
    required JsonValue countDataJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [package.asExpr, updatedAt.asExpr, countDataJson.asExpr],
  );

  /// Insert row into the `downloadCounts` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `updatedAt`, `countDataJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<DownloadCount> upsertValue({
    required String package,
    required DateTime updatedAt,
    required JsonValue countDataJson,
  }) =>
      insertValue(
            package: package,
            updatedAt: updatedAt,
            countDataJson: countDataJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              updatedAt: excluded.updatedAt,
              countDataJson: excluded.countDataJson,
            ),
          );

  /// Bulk insert rows into the `downloadCounts` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<DownloadCount> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) package,
    required DateTime Function(T row) updatedAt,
    required JsonValue Function(T row) countDataJson,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [package, updatedAt, countDataJson],
  );

  /// Delete a single row from the `downloadCounts` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<DownloadCount> delete(String package) =>
      $ForGeneratedCode.deleteSingle(byKey(package), _$DownloadCount._$table);
}

/// Extension methods for building queries against the `downloadCounts` table.
extension QueryDownloadCountExt on Query<(Expr<DownloadCount>,)> {
  /// Lookup a single row in `downloadCounts` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<DownloadCount>,)> byKey(String package) => where(
    (downloadCount) => downloadCount.package.equalsValue(package),
  ).first;

  /// Update all rows in the `downloadCounts` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<DownloadCount> update(
    UpdateSet<DownloadCount> Function(
      Expr<DownloadCount> downloadCount,
      UpdateSet<DownloadCount> Function({
        Expr<String> package,
        Expr<DateTime> updatedAt,
        Expr<JsonValue> countDataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<DownloadCount>(
    this,
    _$DownloadCount._$table,
    (downloadCount) => updateBuilder(
      downloadCount,
      ({
        Expr<String>? package,
        Expr<DateTime>? updatedAt,
        Expr<JsonValue>? countDataJson,
      }) => $ForGeneratedCode.buildUpdate<DownloadCount>([
        package,
        updatedAt,
        countDataJson,
      ]),
    ),
  );

  /// Delete all rows in the `downloadCounts` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<DownloadCount> delete() =>
      $ForGeneratedCode.delete(this, _$DownloadCount._$table);
}

/// Extension methods for building point queries against the `downloadCounts` table.
extension QuerySingleDownloadCountExt on QuerySingle<(Expr<DownloadCount>,)> {
  /// Update the row (if any) in the `downloadCounts` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<DownloadCount> update(
    UpdateSet<DownloadCount> Function(
      Expr<DownloadCount> downloadCount,
      UpdateSet<DownloadCount> Function({
        Expr<String> package,
        Expr<DateTime> updatedAt,
        Expr<JsonValue> countDataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<DownloadCount>(
    this,
    _$DownloadCount._$table,
    (downloadCount) => updateBuilder(
      downloadCount,
      ({
        Expr<String>? package,
        Expr<DateTime>? updatedAt,
        Expr<JsonValue>? countDataJson,
      }) => $ForGeneratedCode.buildUpdate<DownloadCount>([
        package,
        updatedAt,
        countDataJson,
      ]),
    ),
  );

  /// Delete the row (if any) in the `downloadCounts` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<DownloadCount> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$DownloadCount._$table);
}

/// Extension methods for expressions on a row in the `downloadCounts` table.
extension ExpressionDownloadCountExt on Expr<DownloadCount> {
  Expr<String> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The timestamp when the row was last updated.
  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// JSON-encoded `CountData` (total + major/minor/patch range counts).
  Expr<JsonValue> get countDataJson =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.jsonValue);
}

extension ExpressionNullableDownloadCountExt on Expr<DownloadCount?> {
  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// The timestamp when the row was last updated.
  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  /// JSON-encoded `CountData` (total + major/minor/patch range counts).
  Expr<JsonValue?> get countDataJson =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.jsonValue);

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => package.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

/// `Table<DownloadCount>` conflict targets for use with `.onConflict`.
enum DownloadCountConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `package`.
  primaryKey(['package']);

  const DownloadCountConflict(this._fields);

  final List<String> _fields;
}

extension InsertDownloadCountExt on Insert<DownloadCount> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((downloadCount, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<DownloadCount> onConflict(DownloadCountConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictDownloadCountExt on InsertOnConflict<DownloadCount> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `downloadCount` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<DownloadCount> update(
    UpdateSet<DownloadCount> Function(
      Expr<DownloadCount> downloadCount,
      Expr<DownloadCount> excluded,
      UpdateSet<DownloadCount> Function({
        Expr<String> package,
        Expr<DateTime> updatedAt,
        Expr<JsonValue> countDataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<DownloadCount>(
    this,
    (downloadCount, excluded) => updateBuilder(
      downloadCount,
      excluded,
      ({
        Expr<String>? package,
        Expr<DateTime>? updatedAt,
        Expr<JsonValue>? countDataJson,
      }) => $ForGeneratedCode.buildUpdate<DownloadCount>([
        package,
        updatedAt,
        countDataJson,
      ]),
    ),
  );
}

extension InsertSingleDownloadCountExt on InsertSingle<DownloadCount> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((downloadCount, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<DownloadCount> onConflict(
    DownloadCountConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleDownloadCountExt
    on InsertOnConflictSingle<DownloadCount> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `downloadCount` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<DownloadCount> update(
    UpdateSet<DownloadCount> Function(
      Expr<DownloadCount> downloadCount,
      Expr<DownloadCount> excluded,
      UpdateSet<DownloadCount> Function({
        Expr<String> package,
        Expr<DateTime> updatedAt,
        Expr<JsonValue> countDataJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<DownloadCount>(
    this,
    (downloadCount, excluded) => updateBuilder(
      downloadCount,
      excluded,
      ({
        Expr<String>? package,
        Expr<DateTime>? updatedAt,
        Expr<JsonValue>? countDataJson,
      }) => $ForGeneratedCode.buildUpdate<DownloadCount>([
        package,
        updatedAt,
        countDataJson,
      ]),
    ),
  );
}

final class _$PublisherRow extends PublisherRow {
  _$PublisherRow._(
    this.publisherId,
    this.description,
    this.websiteUrl,
    this.contactEmail,
    this.createdAt,
    this.updatedAt,
    this.isAbandoned,
    this.isModerated,
    this.moderatedAt,
  );

  @override
  final String publisherId;

  @override
  final String? description;

  @override
  final String? websiteUrl;

  @override
  final String? contactEmail;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  @override
  final bool isAbandoned;

  @override
  final bool isModerated;

  @override
  final DateTime? moderatedAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'publishers',
    columns: <String>[
      'publisher_id',
      'description',
      'website_url',
      'contact_email',
      'created_at',
      'updated_at',
      'is_abandoned',
      'is_moderated',
      'moderated_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['publisher_id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$PublisherRow._$fromDatabase,
  );

  static PublisherRow? _$fromDatabase(RowReader row) {
    final publisherId = row.readString();
    final description = row.readString();
    final websiteUrl = row.readString();
    final contactEmail = row.readString();
    final createdAt = row.readDateTime();
    final updatedAt = row.readDateTime();
    final isAbandoned = row.readBool();
    final isModerated = row.readBool();
    final moderatedAt = row.readDateTime();
    if (publisherId == null &&
        description == null &&
        websiteUrl == null &&
        contactEmail == null &&
        createdAt == null &&
        updatedAt == null &&
        isAbandoned == null &&
        isModerated == null &&
        moderatedAt == null) {
      return null;
    }
    return _$PublisherRow._(
      publisherId!,
      description,
      websiteUrl,
      contactEmail,
      createdAt!,
      updatedAt!,
      isAbandoned!,
      isModerated!,
      moderatedAt,
    );
  }

  @override
  String toString() =>
      'PublisherRow(publisherId: "$publisherId", description: "$description", websiteUrl: "$websiteUrl", contactEmail: "$contactEmail", createdAt: "$createdAt", updatedAt: "$updatedAt", isAbandoned: "$isAbandoned", isModerated: "$isModerated", moderatedAt: "$moderatedAt")';
}

/// Extension methods for table defined in [PublisherRow].
extension TablePublisherRowExt on Table<PublisherRow> {
  /// Insert row into the `publishers` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PublisherRow> insert({
    required Expr<String> publisherId,
    Expr<String?>? description,
    Expr<String?>? websiteUrl,
    Expr<String?>? contactEmail,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<bool> isAbandoned,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      publisherId,
      description,
      websiteUrl,
      contactEmail,
      createdAt,
      updatedAt,
      isAbandoned,
      isModerated,
      moderatedAt,
    ],
  );

  /// Insert row into the `publishers` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `description`, `websiteUrl`, `contactEmail`, `createdAt`, `updatedAt`, `isAbandoned`, `isModerated`, `moderatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PublisherRow> upsert({
    required Expr<String> publisherId,
    Expr<String?>? description,
    Expr<String?>? websiteUrl,
    Expr<String?>? contactEmail,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<bool> isAbandoned,
    required Expr<bool> isModerated,
    Expr<DateTime?>? moderatedAt,
  }) =>
      insert(
            publisherId: publisherId,
            description: description,
            websiteUrl: websiteUrl,
            contactEmail: contactEmail,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isAbandoned: isAbandoned,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              description: excluded.description,
              websiteUrl: excluded.websiteUrl,
              contactEmail: excluded.contactEmail,
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              isAbandoned: excluded.isAbandoned,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
            ),
          );

  /// Insert row into the `publishers` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PublisherRow> insertValue({
    required String publisherId,
    String? description,
    String? websiteUrl,
    String? contactEmail,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isAbandoned,
    required bool isModerated,
    DateTime? moderatedAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      publisherId.asExpr,
      description.asExpr,
      websiteUrl.asExpr,
      contactEmail.asExpr,
      createdAt.asExpr,
      updatedAt.asExpr,
      isAbandoned.asExpr,
      isModerated.asExpr,
      moderatedAt.asExpr,
    ],
  );

  /// Insert row into the `publishers` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `description`, `websiteUrl`, `contactEmail`, `createdAt`, `updatedAt`, `isAbandoned`, `isModerated`, `moderatedAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PublisherRow> upsertValue({
    required String publisherId,
    String? description,
    String? websiteUrl,
    String? contactEmail,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isAbandoned,
    required bool isModerated,
    DateTime? moderatedAt,
  }) =>
      insertValue(
            publisherId: publisherId,
            description: description,
            websiteUrl: websiteUrl,
            contactEmail: contactEmail,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isAbandoned: isAbandoned,
            isModerated: isModerated,
            moderatedAt: moderatedAt,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              description: excluded.description,
              websiteUrl: excluded.websiteUrl,
              contactEmail: excluded.contactEmail,
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              isAbandoned: excluded.isAbandoned,
              isModerated: excluded.isModerated,
              moderatedAt: excluded.moderatedAt,
            ),
          );

  /// Bulk insert rows into the `publishers` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PublisherRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) publisherId,
    String? Function(T row)? description,
    String? Function(T row)? websiteUrl,
    String? Function(T row)? contactEmail,
    required DateTime Function(T row) createdAt,
    required DateTime Function(T row) updatedAt,
    required bool Function(T row) isAbandoned,
    required bool Function(T row) isModerated,
    DateTime? Function(T row)? moderatedAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      publisherId,
      description,
      websiteUrl,
      contactEmail,
      createdAt,
      updatedAt,
      isAbandoned,
      isModerated,
      moderatedAt,
    ],
  );

  /// Delete a single row from the `publishers` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PublisherRow> delete(String publisherId) => $ForGeneratedCode
      .deleteSingle(byKey(publisherId), _$PublisherRow._$table);
}

/// Extension methods for building queries against the `publishers` table.
extension QueryPublisherRowExt on Query<(Expr<PublisherRow>,)> {
  /// Lookup a single row in `publishers` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PublisherRow>,)> byKey(String publisherId) => where(
    (publisherRow) => publisherRow.publisherId.equalsValue(publisherId),
  ).first;

  /// Update all rows in the `publishers` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PublisherRow> update(
    UpdateSet<PublisherRow> Function(
      Expr<PublisherRow> publisherRow,
      UpdateSet<PublisherRow> Function({
        Expr<String> publisherId,
        Expr<String?> description,
        Expr<String?> websiteUrl,
        Expr<String?> contactEmail,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<bool> isAbandoned,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PublisherRow>(
    this,
    _$PublisherRow._$table,
    (publisherRow) => updateBuilder(
      publisherRow,
      ({
        Expr<String>? publisherId,
        Expr<String?>? description,
        Expr<String?>? websiteUrl,
        Expr<String?>? contactEmail,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<bool>? isAbandoned,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
      }) => $ForGeneratedCode.buildUpdate<PublisherRow>([
        publisherId,
        description,
        websiteUrl,
        contactEmail,
        createdAt,
        updatedAt,
        isAbandoned,
        isModerated,
        moderatedAt,
      ]),
    ),
  );

  /// Delete all rows in the `publishers` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PublisherRow> delete() =>
      $ForGeneratedCode.delete(this, _$PublisherRow._$table);
}

/// Extension methods for building point queries against the `publishers` table.
extension QuerySinglePublisherRowExt on QuerySingle<(Expr<PublisherRow>,)> {
  /// Update the row (if any) in the `publishers` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PublisherRow> update(
    UpdateSet<PublisherRow> Function(
      Expr<PublisherRow> publisherRow,
      UpdateSet<PublisherRow> Function({
        Expr<String> publisherId,
        Expr<String?> description,
        Expr<String?> websiteUrl,
        Expr<String?> contactEmail,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<bool> isAbandoned,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PublisherRow>(
    this,
    _$PublisherRow._$table,
    (publisherRow) => updateBuilder(
      publisherRow,
      ({
        Expr<String>? publisherId,
        Expr<String?>? description,
        Expr<String?>? websiteUrl,
        Expr<String?>? contactEmail,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<bool>? isAbandoned,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
      }) => $ForGeneratedCode.buildUpdate<PublisherRow>([
        publisherId,
        description,
        websiteUrl,
        contactEmail,
        createdAt,
        updatedAt,
        isAbandoned,
        isModerated,
        moderatedAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `publishers` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PublisherRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PublisherRow._$table);
}

/// Extension methods for expressions on a row in the `publishers` table.
extension ExpressionPublisherRowExt on Expr<PublisherRow> {
  /// The domain name of the publisher.
  Expr<String> get publisherId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Markdown formatted description.
  Expr<String?> get description =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get websiteUrl =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// `null` when the publisher is abandoned and the address is purged.
  Expr<String?> get contactEmail =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);

  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  Expr<bool> get isAbandoned =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.boolean);

  Expr<bool> get isModerated =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packages` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageRow] rows,
  /// where [PackageRow.publisherId]
  /// references [PublisherRow.publisherId]
  /// in this row.
  SubQuery<(Expr<PackageRow>,)> get packages => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId));

  /// Get [SubQuery] of rows from the `publisherMembers` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PublisherMemberRow] rows,
  /// where [PublisherMemberRow.publisherId]
  /// references [PublisherRow.publisherId]
  /// in this row.
  SubQuery<(Expr<PublisherMemberRow>,)> get members => $ForGeneratedCode
      .subqueryTable(_$PublisherMemberRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId));
}

extension ExpressionNullablePublisherRowExt on Expr<PublisherRow?> {
  /// The domain name of the publisher.
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  /// Markdown formatted description.
  Expr<String?> get description =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get websiteUrl =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// `null` when the publisher is abandoned and the address is purged.
  Expr<String?> get contactEmail =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.dateTime);

  Expr<bool?> get isAbandoned =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.boolean);

  Expr<bool?> get isModerated =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.boolean);

  Expr<DateTime?> get moderatedAt =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `packages` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PackageRow] rows,
  /// where [PackageRow.publisherId]
  /// references [PublisherRow.publisherId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PackageRow>,)> get packages => $ForGeneratedCode
      .subqueryTable(_$PackageRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId));

  /// Get [SubQuery] of rows from the `publisherMembers` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [PublisherMemberRow] rows,
  /// where [PublisherMemberRow.publisherId]
  /// references [PublisherRow.publisherId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<PublisherMemberRow>,)> get members => $ForGeneratedCode
      .subqueryTable(_$PublisherMemberRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId));

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => publisherId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPublisherRowPackageRowExt
    on InnerJoin<(Expr<PublisherRow>,), (Expr<PackageRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PackageRow.publisherId].
  Query<(Expr<PublisherRow>, Expr<PackageRow>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

extension LeftJoinPublisherRowPackageRowExt
    on LeftJoin<(Expr<PublisherRow>,), (Expr<PackageRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PackageRow.publisherId].
  Query<(Expr<PublisherRow>, Expr<PackageRow?>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

extension RightJoinPublisherRowPackageRowExt
    on RightJoin<(Expr<PublisherRow>,), (Expr<PackageRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PackageRow.publisherId].
  Query<(Expr<PublisherRow?>, Expr<PackageRow>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

extension InnerJoinPublisherRowPublisherMemberRowExt
    on InnerJoin<(Expr<PublisherRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PublisherMemberRow.publisherId].
  Query<(Expr<PublisherRow>, Expr<PublisherMemberRow>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

extension LeftJoinPublisherRowPublisherMemberRowExt
    on LeftJoin<(Expr<PublisherRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PublisherMemberRow.publisherId].
  Query<(Expr<PublisherRow>, Expr<PublisherMemberRow?>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

extension RightJoinPublisherRowPublisherMemberRowExt
    on RightJoin<(Expr<PublisherRow>,), (Expr<PublisherMemberRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherRow.publisherId] = [PublisherMemberRow.publisherId].
  Query<(Expr<PublisherRow?>, Expr<PublisherMemberRow>)> usingPublisher() =>
      on((a, b) => a.publisherId.equalsUnlessNull(b.publisherId));
}

/// `Table<PublisherRow>` conflict targets for use with `.onConflict`.
enum PublisherRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `publisherId`.
  primaryKey(['publisher_id']);

  const PublisherRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertPublisherRowExt on Insert<PublisherRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((publisherRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PublisherRow> onConflict(PublisherRowConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPublisherRowExt on InsertOnConflict<PublisherRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `publisherRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PublisherRow> update(
    UpdateSet<PublisherRow> Function(
      Expr<PublisherRow> publisherRow,
      Expr<PublisherRow> excluded,
      UpdateSet<PublisherRow> Function({
        Expr<String> publisherId,
        Expr<String?> description,
        Expr<String?> websiteUrl,
        Expr<String?> contactEmail,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<bool> isAbandoned,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PublisherRow>(
    this,
    (publisherRow, excluded) => updateBuilder(
      publisherRow,
      excluded,
      ({
        Expr<String>? publisherId,
        Expr<String?>? description,
        Expr<String?>? websiteUrl,
        Expr<String?>? contactEmail,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<bool>? isAbandoned,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
      }) => $ForGeneratedCode.buildUpdate<PublisherRow>([
        publisherId,
        description,
        websiteUrl,
        contactEmail,
        createdAt,
        updatedAt,
        isAbandoned,
        isModerated,
        moderatedAt,
      ]),
    ),
  );
}

extension InsertSinglePublisherRowExt on InsertSingle<PublisherRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((publisherRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PublisherRow> onConflict(
    PublisherRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePublisherRowExt
    on InsertOnConflictSingle<PublisherRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `publisherRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PublisherRow> update(
    UpdateSet<PublisherRow> Function(
      Expr<PublisherRow> publisherRow,
      Expr<PublisherRow> excluded,
      UpdateSet<PublisherRow> Function({
        Expr<String> publisherId,
        Expr<String?> description,
        Expr<String?> websiteUrl,
        Expr<String?> contactEmail,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<bool> isAbandoned,
        Expr<bool> isModerated,
        Expr<DateTime?> moderatedAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PublisherRow>(
    this,
    (publisherRow, excluded) => updateBuilder(
      publisherRow,
      excluded,
      ({
        Expr<String>? publisherId,
        Expr<String?>? description,
        Expr<String?>? websiteUrl,
        Expr<String?>? contactEmail,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<bool>? isAbandoned,
        Expr<bool>? isModerated,
        Expr<DateTime?>? moderatedAt,
      }) => $ForGeneratedCode.buildUpdate<PublisherRow>([
        publisherId,
        description,
        websiteUrl,
        contactEmail,
        createdAt,
        updatedAt,
        isAbandoned,
        isModerated,
        moderatedAt,
      ]),
    ),
  );
}

final class _$PublisherMemberRow extends PublisherMemberRow {
  _$PublisherMemberRow._(
    this.publisherId,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.role,
  );

  @override
  final String publisherId;

  @override
  final String userId;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  @override
  final String role;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'publisher_members',
    columns: <String>[
      'publisher_id',
      'user_id',
      'created_at',
      'updated_at',
      'role',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['publisher_id', 'user_id'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'publisher',
        columns: ['publisher_id'],
        referencedTable: 'publishers',
        referencedColumns: ['publisher_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'user',
        columns: ['user_id'],
        referencedTable: 'users',
        referencedColumns: ['user_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: 'userPublisher',
        sqlName: 'user_publisher',
        columns: ['user_id', 'publisher_id'],
      ),
    ],
    readRow: _$PublisherMemberRow._$fromDatabase,
  );

  static PublisherMemberRow? _$fromDatabase(RowReader row) {
    final publisherId = row.readString();
    final userId = row.readString();
    final createdAt = row.readDateTime();
    final updatedAt = row.readDateTime();
    final role = row.readString();
    if (publisherId == null &&
        userId == null &&
        createdAt == null &&
        updatedAt == null &&
        role == null) {
      return null;
    }
    return _$PublisherMemberRow._(
      publisherId!,
      userId!,
      createdAt!,
      updatedAt!,
      role!,
    );
  }

  @override
  String toString() =>
      'PublisherMemberRow(publisherId: "$publisherId", userId: "$userId", createdAt: "$createdAt", updatedAt: "$updatedAt", role: "$role")';
}

/// Extension methods for table defined in [PublisherMemberRow].
extension TablePublisherMemberRowExt on Table<PublisherMemberRow> {
  /// Insert row into the `publisherMembers` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PublisherMemberRow> insert({
    required Expr<String> publisherId,
    required Expr<String> userId,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<String> role,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [publisherId, userId, createdAt, updatedAt, role],
  );

  /// Insert row into the `publisherMembers` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `updatedAt`, `role`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PublisherMemberRow> upsert({
    required Expr<String> publisherId,
    required Expr<String> userId,
    required Expr<DateTime> createdAt,
    required Expr<DateTime> updatedAt,
    required Expr<String> role,
  }) =>
      insert(
            publisherId: publisherId,
            userId: userId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            role: role,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              role: excluded.role,
            ),
          );

  /// Insert row into the `publisherMembers` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<PublisherMemberRow> insertValue({
    required String publisherId,
    required String userId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String role,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      publisherId.asExpr,
      userId.asExpr,
      createdAt.asExpr,
      updatedAt.asExpr,
      role.asExpr,
    ],
  );

  /// Insert row into the `publisherMembers` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `createdAt`, `updatedAt`, `role`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<PublisherMemberRow> upsertValue({
    required String publisherId,
    required String userId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String role,
  }) =>
      insertValue(
            publisherId: publisherId,
            userId: userId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            role: role,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              createdAt: excluded.createdAt,
              updatedAt: excluded.updatedAt,
              role: excluded.role,
            ),
          );

  /// Bulk insert rows into the `publisherMembers` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<PublisherMemberRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) publisherId,
    required String Function(T row) userId,
    required DateTime Function(T row) createdAt,
    required DateTime Function(T row) updatedAt,
    required String Function(T row) role,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [publisherId, userId, createdAt, updatedAt, role],
  );

  /// Delete a single row from the `publisherMembers` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<PublisherMemberRow> delete(String publisherId, String userId) =>
      $ForGeneratedCode.deleteSingle(
        byKey(publisherId, userId),
        _$PublisherMemberRow._$table,
      );
}

/// Extension methods for building queries against the `publisherMembers` table.
extension QueryPublisherMemberRowExt on Query<(Expr<PublisherMemberRow>,)> {
  /// Lookup a single row in `publisherMembers` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<PublisherMemberRow>,)> byKey(
    String publisherId,
    String userId,
  ) => where(
    (publisherMemberRow) =>
        publisherMemberRow.publisherId.equalsValue(publisherId) &
        publisherMemberRow.userId.equalsValue(userId),
  ).first;

  /// Update all rows in the `publisherMembers` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<PublisherMemberRow> update(
    UpdateSet<PublisherMemberRow> Function(
      Expr<PublisherMemberRow> publisherMemberRow,
      UpdateSet<PublisherMemberRow> Function({
        Expr<String> publisherId,
        Expr<String> userId,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<String> role,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<PublisherMemberRow>(
    this,
    _$PublisherMemberRow._$table,
    (publisherMemberRow) => updateBuilder(
      publisherMemberRow,
      ({
        Expr<String>? publisherId,
        Expr<String>? userId,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<String>? role,
      }) => $ForGeneratedCode.buildUpdate<PublisherMemberRow>([
        publisherId,
        userId,
        createdAt,
        updatedAt,
        role,
      ]),
    ),
  );

  /// Delete all rows in the `publisherMembers` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<PublisherMemberRow> delete() =>
      $ForGeneratedCode.delete(this, _$PublisherMemberRow._$table);
}

/// Extension methods for building point queries against the `publisherMembers` table.
extension QuerySinglePublisherMemberRowExt
    on QuerySingle<(Expr<PublisherMemberRow>,)> {
  /// Update the row (if any) in the `publisherMembers` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<PublisherMemberRow> update(
    UpdateSet<PublisherMemberRow> Function(
      Expr<PublisherMemberRow> publisherMemberRow,
      UpdateSet<PublisherMemberRow> Function({
        Expr<String> publisherId,
        Expr<String> userId,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<String> role,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<PublisherMemberRow>(
    this,
    _$PublisherMemberRow._$table,
    (publisherMemberRow) => updateBuilder(
      publisherMemberRow,
      ({
        Expr<String>? publisherId,
        Expr<String>? userId,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<String>? role,
      }) => $ForGeneratedCode.buildUpdate<PublisherMemberRow>([
        publisherId,
        userId,
        createdAt,
        updatedAt,
        role,
      ]),
    ),
  );

  /// Delete the row (if any) in the `publisherMembers` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<PublisherMemberRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$PublisherMemberRow._$table);
}

/// Extension methods for expressions on a row in the `publisherMembers` table.
extension ExpressionPublisherMemberRowExt on Expr<PublisherMemberRow> {
  Expr<String> get publisherId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  Expr<DateTime> get updatedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// One of the `PublisherMemberRole` values.
  Expr<String> get role =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `publishers` referenced in
  /// [publisherId].
  ///
  /// The gets the row from table `publishers` where
  /// [PublisherRow.publisherId]
  /// is equal to [publisherId].
  Expr<PublisherRow> get publisher => $ForGeneratedCode
      .subqueryTable(_$PublisherRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId))
      .first
      .asNotNull();

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId].
  Expr<UserRow> get user => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first
      .asNotNull();
}

extension ExpressionNullablePublisherMemberRowExt on Expr<PublisherMemberRow?> {
  Expr<String?> get publisherId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get userId =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<DateTime?> get createdAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get updatedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// One of the `PublisherMemberRole` values.
  Expr<String?> get role =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `publishers` referenced in
  /// [publisherId].
  ///
  /// The gets the row from table `publishers` where
  /// [PublisherRow.publisherId]
  /// is equal to [publisherId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<PublisherRow?> get publisher => $ForGeneratedCode
      .subqueryTable(_$PublisherRow._$table)
      .where((r) => r.publisherId.equalsUnlessNull(publisherId))
      .first;

  /// Do a subquery lookup of the row from table
  /// `users` referenced in
  /// [userId].
  ///
  /// The gets the row from table `users` where
  /// [UserRow.userId]
  /// is equal to [userId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<UserRow?> get user => $ForGeneratedCode
      .subqueryTable(_$UserRow._$table)
      .where((r) => r.userId.equalsUnlessNull(userId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => publisherId.isNotNull() & userId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinPublisherMemberRowPublisherRowExt
    on InnerJoin<(Expr<PublisherMemberRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PublisherMemberRow>, Expr<PublisherRow>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

extension LeftJoinPublisherMemberRowPublisherRowExt
    on LeftJoin<(Expr<PublisherMemberRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PublisherMemberRow>, Expr<PublisherRow?>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

extension RightJoinPublisherMemberRowPublisherRowExt
    on RightJoin<(Expr<PublisherMemberRow>,), (Expr<PublisherRow>,)> {
  /// Join using the `publisher` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.publisherId] = [PublisherRow.publisherId].
  Query<(Expr<PublisherMemberRow?>, Expr<PublisherRow>)> usingPublisher() =>
      on((a, b) => b.publisherId.equalsUnlessNull(a.publisherId));
}

extension InnerJoinPublisherMemberRowUserRowExt
    on InnerJoin<(Expr<PublisherMemberRow>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.userId] = [UserRow.userId].
  Query<(Expr<PublisherMemberRow>, Expr<UserRow>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension LeftJoinPublisherMemberRowUserRowExt
    on LeftJoin<(Expr<PublisherMemberRow>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.userId] = [UserRow.userId].
  Query<(Expr<PublisherMemberRow>, Expr<UserRow?>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

extension RightJoinPublisherMemberRowUserRowExt
    on RightJoin<(Expr<PublisherMemberRow>,), (Expr<UserRow>,)> {
  /// Join using the `user` _foreign key_.
  ///
  /// This will match rows where [PublisherMemberRow.userId] = [UserRow.userId].
  Query<(Expr<PublisherMemberRow?>, Expr<UserRow>)> usingUser() =>
      on((a, b) => b.userId.equalsUnlessNull(a.userId));
}

/// `Table<PublisherMemberRow>` conflict targets for use with `.onConflict`.
enum PublisherMemberRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `publisherId`, `userId`.
  primaryKey(['publisher_id', 'user_id']);

  const PublisherMemberRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertPublisherMemberRowExt on Insert<PublisherMemberRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((publisherMemberRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<PublisherMemberRow> onConflict(
    PublisherMemberRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictPublisherMemberRowExt
    on InsertOnConflict<PublisherMemberRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `publisherMemberRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<PublisherMemberRow> update(
    UpdateSet<PublisherMemberRow> Function(
      Expr<PublisherMemberRow> publisherMemberRow,
      Expr<PublisherMemberRow> excluded,
      UpdateSet<PublisherMemberRow> Function({
        Expr<String> publisherId,
        Expr<String> userId,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<String> role,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<PublisherMemberRow>(
    this,
    (publisherMemberRow, excluded) => updateBuilder(
      publisherMemberRow,
      excluded,
      ({
        Expr<String>? publisherId,
        Expr<String>? userId,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<String>? role,
      }) => $ForGeneratedCode.buildUpdate<PublisherMemberRow>([
        publisherId,
        userId,
        createdAt,
        updatedAt,
        role,
      ]),
    ),
  );
}

extension InsertSinglePublisherMemberRowExt
    on InsertSingle<PublisherMemberRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((publisherMemberRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<PublisherMemberRow> onConflict(
    PublisherMemberRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSinglePublisherMemberRowExt
    on InsertOnConflictSingle<PublisherMemberRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `publisherMemberRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<PublisherMemberRow> update(
    UpdateSet<PublisherMemberRow> Function(
      Expr<PublisherMemberRow> publisherMemberRow,
      Expr<PublisherMemberRow> excluded,
      UpdateSet<PublisherMemberRow> Function({
        Expr<String> publisherId,
        Expr<String> userId,
        Expr<DateTime> createdAt,
        Expr<DateTime> updatedAt,
        Expr<String> role,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<PublisherMemberRow>(
    this,
    (publisherMemberRow, excluded) => updateBuilder(
      publisherMemberRow,
      excluded,
      ({
        Expr<String>? publisherId,
        Expr<String>? userId,
        Expr<DateTime>? createdAt,
        Expr<DateTime>? updatedAt,
        Expr<String>? role,
      }) => $ForGeneratedCode.buildUpdate<PublisherMemberRow>([
        publisherId,
        userId,
        createdAt,
        updatedAt,
        role,
      ]),
    ),
  );
}

final class _$SecurityAdvisoryRow extends SecurityAdvisoryRow {
  _$SecurityAdvisoryRow._(
    this.advisoryId,
    this.publishedAt,
    this.modifiedAt,
    this.syncedAt,
    this.osvJson,
  );

  @override
  final String advisoryId;

  @override
  final DateTime publishedAt;

  @override
  final DateTime modifiedAt;

  @override
  final DateTime syncedAt;

  @override
  final JsonValue osvJson;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'security_advisories',
    columns: <String>[
      'advisory_id',
      'published_at',
      'modified_at',
      'synced_at',
      'osv_json',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.jsonValue,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['advisory_id'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [],
    readRow: _$SecurityAdvisoryRow._$fromDatabase,
  );

  static SecurityAdvisoryRow? _$fromDatabase(RowReader row) {
    final advisoryId = row.readString();
    final publishedAt = row.readDateTime();
    final modifiedAt = row.readDateTime();
    final syncedAt = row.readDateTime();
    final osvJson = row.readJsonValue();
    if (advisoryId == null &&
        publishedAt == null &&
        modifiedAt == null &&
        syncedAt == null &&
        osvJson == null) {
      return null;
    }
    return _$SecurityAdvisoryRow._(
      advisoryId!,
      publishedAt!,
      modifiedAt!,
      syncedAt!,
      osvJson!,
    );
  }

  @override
  String toString() =>
      'SecurityAdvisoryRow(advisoryId: "$advisoryId", publishedAt: "$publishedAt", modifiedAt: "$modifiedAt", syncedAt: "$syncedAt", osvJson: "$osvJson")';
}

/// Extension methods for table defined in [SecurityAdvisoryRow].
extension TableSecurityAdvisoryRowExt on Table<SecurityAdvisoryRow> {
  /// Insert row into the `securityAdvisories` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<SecurityAdvisoryRow> insert({
    required Expr<String> advisoryId,
    required Expr<DateTime> publishedAt,
    required Expr<DateTime> modifiedAt,
    required Expr<DateTime> syncedAt,
    required Expr<JsonValue> osvJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [advisoryId, publishedAt, modifiedAt, syncedAt, osvJson],
  );

  /// Insert row into the `securityAdvisories` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `publishedAt`, `modifiedAt`, `syncedAt`, `osvJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<SecurityAdvisoryRow> upsert({
    required Expr<String> advisoryId,
    required Expr<DateTime> publishedAt,
    required Expr<DateTime> modifiedAt,
    required Expr<DateTime> syncedAt,
    required Expr<JsonValue> osvJson,
  }) =>
      insert(
            advisoryId: advisoryId,
            publishedAt: publishedAt,
            modifiedAt: modifiedAt,
            syncedAt: syncedAt,
            osvJson: osvJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              publishedAt: excluded.publishedAt,
              modifiedAt: excluded.modifiedAt,
              syncedAt: excluded.syncedAt,
              osvJson: excluded.osvJson,
            ),
          );

  /// Insert row into the `securityAdvisories` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<SecurityAdvisoryRow> insertValue({
    required String advisoryId,
    required DateTime publishedAt,
    required DateTime modifiedAt,
    required DateTime syncedAt,
    required JsonValue osvJson,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      advisoryId.asExpr,
      publishedAt.asExpr,
      modifiedAt.asExpr,
      syncedAt.asExpr,
      osvJson.asExpr,
    ],
  );

  /// Insert row into the `securityAdvisories` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `publishedAt`, `modifiedAt`, `syncedAt`, `osvJson`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<SecurityAdvisoryRow> upsertValue({
    required String advisoryId,
    required DateTime publishedAt,
    required DateTime modifiedAt,
    required DateTime syncedAt,
    required JsonValue osvJson,
  }) =>
      insertValue(
            advisoryId: advisoryId,
            publishedAt: publishedAt,
            modifiedAt: modifiedAt,
            syncedAt: syncedAt,
            osvJson: osvJson,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              publishedAt: excluded.publishedAt,
              modifiedAt: excluded.modifiedAt,
              syncedAt: excluded.syncedAt,
              osvJson: excluded.osvJson,
            ),
          );

  /// Bulk insert rows into the `securityAdvisories` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<SecurityAdvisoryRow> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) advisoryId,
    required DateTime Function(T row) publishedAt,
    required DateTime Function(T row) modifiedAt,
    required DateTime Function(T row) syncedAt,
    required JsonValue Function(T row) osvJson,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [advisoryId, publishedAt, modifiedAt, syncedAt, osvJson],
  );

  /// Delete a single row from the `securityAdvisories` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<SecurityAdvisoryRow> delete(String advisoryId) =>
      $ForGeneratedCode.deleteSingle(
        byKey(advisoryId),
        _$SecurityAdvisoryRow._$table,
      );
}

/// Extension methods for building queries against the `securityAdvisories` table.
extension QuerySecurityAdvisoryRowExt on Query<(Expr<SecurityAdvisoryRow>,)> {
  /// Lookup a single row in `securityAdvisories` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<SecurityAdvisoryRow>,)> byKey(String advisoryId) => where(
    (securityAdvisoryRow) =>
        securityAdvisoryRow.advisoryId.equalsValue(advisoryId),
  ).first;

  /// Update all rows in the `securityAdvisories` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<SecurityAdvisoryRow> update(
    UpdateSet<SecurityAdvisoryRow> Function(
      Expr<SecurityAdvisoryRow> securityAdvisoryRow,
      UpdateSet<SecurityAdvisoryRow> Function({
        Expr<String> advisoryId,
        Expr<DateTime> publishedAt,
        Expr<DateTime> modifiedAt,
        Expr<DateTime> syncedAt,
        Expr<JsonValue> osvJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<SecurityAdvisoryRow>(
    this,
    _$SecurityAdvisoryRow._$table,
    (securityAdvisoryRow) => updateBuilder(
      securityAdvisoryRow,
      ({
        Expr<String>? advisoryId,
        Expr<DateTime>? publishedAt,
        Expr<DateTime>? modifiedAt,
        Expr<DateTime>? syncedAt,
        Expr<JsonValue>? osvJson,
      }) => $ForGeneratedCode.buildUpdate<SecurityAdvisoryRow>([
        advisoryId,
        publishedAt,
        modifiedAt,
        syncedAt,
        osvJson,
      ]),
    ),
  );

  /// Delete all rows in the `securityAdvisories` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<SecurityAdvisoryRow> delete() =>
      $ForGeneratedCode.delete(this, _$SecurityAdvisoryRow._$table);
}

/// Extension methods for building point queries against the `securityAdvisories` table.
extension QuerySingleSecurityAdvisoryRowExt
    on QuerySingle<(Expr<SecurityAdvisoryRow>,)> {
  /// Update the row (if any) in the `securityAdvisories` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<SecurityAdvisoryRow> update(
    UpdateSet<SecurityAdvisoryRow> Function(
      Expr<SecurityAdvisoryRow> securityAdvisoryRow,
      UpdateSet<SecurityAdvisoryRow> Function({
        Expr<String> advisoryId,
        Expr<DateTime> publishedAt,
        Expr<DateTime> modifiedAt,
        Expr<DateTime> syncedAt,
        Expr<JsonValue> osvJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<SecurityAdvisoryRow>(
    this,
    _$SecurityAdvisoryRow._$table,
    (securityAdvisoryRow) => updateBuilder(
      securityAdvisoryRow,
      ({
        Expr<String>? advisoryId,
        Expr<DateTime>? publishedAt,
        Expr<DateTime>? modifiedAt,
        Expr<DateTime>? syncedAt,
        Expr<JsonValue>? osvJson,
      }) => $ForGeneratedCode.buildUpdate<SecurityAdvisoryRow>([
        advisoryId,
        publishedAt,
        modifiedAt,
        syncedAt,
        osvJson,
      ]),
    ),
  );

  /// Delete the row (if any) in the `securityAdvisories` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<SecurityAdvisoryRow> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$SecurityAdvisoryRow._$table);
}

/// Extension methods for expressions on a row in the `securityAdvisories` table.
extension ExpressionSecurityAdvisoryRowExt on Expr<SecurityAdvisoryRow> {
  /// The OSV advisory id.
  Expr<String> get advisoryId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime> get publishedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  Expr<DateTime> get modifiedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The time this advisory was last synced (ingested) from the upstream
  /// OSV source. Used to drive cache invalidation for packages affected
  /// by this advisory.
  Expr<DateTime> get syncedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The full OSV advisory record, as JSON.
  Expr<JsonValue> get osvJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// Get [SubQuery] of rows from the `securityAdvisoryPackages` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [SecurityAdvisoryPackage] rows,
  /// where [SecurityAdvisoryPackage.advisoryId]
  /// references [SecurityAdvisoryRow.advisoryId]
  /// in this row.
  SubQuery<(Expr<SecurityAdvisoryPackage>,)> get affectedPackages =>
      $ForGeneratedCode
          .subqueryTable(_$SecurityAdvisoryPackage._$table)
          .where((r) => r.advisoryId.equalsUnlessNull(advisoryId));
}

extension ExpressionNullableSecurityAdvisoryRowExt
    on Expr<SecurityAdvisoryRow?> {
  /// The OSV advisory id.
  Expr<String?> get advisoryId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<DateTime?> get publishedAt =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.dateTime);

  Expr<DateTime?> get modifiedAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// The time this advisory was last synced (ingested) from the upstream
  /// OSV source. Used to drive cache invalidation for packages affected
  /// by this advisory.
  Expr<DateTime?> get syncedAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The full OSV advisory record, as JSON.
  Expr<JsonValue?> get osvJson =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.jsonValue);

  /// Get [SubQuery] of rows from the `securityAdvisoryPackages` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [SecurityAdvisoryPackage] rows,
  /// where [SecurityAdvisoryPackage.advisoryId]
  /// references [SecurityAdvisoryRow.advisoryId]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<SecurityAdvisoryPackage>,)> get affectedPackages =>
      $ForGeneratedCode
          .subqueryTable(_$SecurityAdvisoryPackage._$table)
          .where((r) => r.advisoryId.equalsUnlessNull(advisoryId));

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => advisoryId.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinSecurityAdvisoryRowSecurityAdvisoryPackageExt
    on
        InnerJoin<
          (Expr<SecurityAdvisoryRow>,),
          (Expr<SecurityAdvisoryPackage>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryRow.advisoryId] = [SecurityAdvisoryPackage.advisoryId].
  Query<(Expr<SecurityAdvisoryRow>, Expr<SecurityAdvisoryPackage>)>
  usingAdvisory() => on((a, b) => a.advisoryId.equalsUnlessNull(b.advisoryId));
}

extension LeftJoinSecurityAdvisoryRowSecurityAdvisoryPackageExt
    on
        LeftJoin<
          (Expr<SecurityAdvisoryRow>,),
          (Expr<SecurityAdvisoryPackage>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryRow.advisoryId] = [SecurityAdvisoryPackage.advisoryId].
  Query<(Expr<SecurityAdvisoryRow>, Expr<SecurityAdvisoryPackage?>)>
  usingAdvisory() => on((a, b) => a.advisoryId.equalsUnlessNull(b.advisoryId));
}

extension RightJoinSecurityAdvisoryRowSecurityAdvisoryPackageExt
    on
        RightJoin<
          (Expr<SecurityAdvisoryRow>,),
          (Expr<SecurityAdvisoryPackage>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryRow.advisoryId] = [SecurityAdvisoryPackage.advisoryId].
  Query<(Expr<SecurityAdvisoryRow?>, Expr<SecurityAdvisoryPackage>)>
  usingAdvisory() => on((a, b) => a.advisoryId.equalsUnlessNull(b.advisoryId));
}

/// `Table<SecurityAdvisoryRow>` conflict targets for use with `.onConflict`.
enum SecurityAdvisoryRowConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `advisoryId`.
  primaryKey(['advisory_id']);

  const SecurityAdvisoryRowConflict(this._fields);

  final List<String> _fields;
}

extension InsertSecurityAdvisoryRowExt on Insert<SecurityAdvisoryRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((securityAdvisoryRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<SecurityAdvisoryRow> onConflict(
    SecurityAdvisoryRowConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictSecurityAdvisoryRowExt
    on InsertOnConflict<SecurityAdvisoryRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `securityAdvisoryRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<SecurityAdvisoryRow> update(
    UpdateSet<SecurityAdvisoryRow> Function(
      Expr<SecurityAdvisoryRow> securityAdvisoryRow,
      Expr<SecurityAdvisoryRow> excluded,
      UpdateSet<SecurityAdvisoryRow> Function({
        Expr<String> advisoryId,
        Expr<DateTime> publishedAt,
        Expr<DateTime> modifiedAt,
        Expr<DateTime> syncedAt,
        Expr<JsonValue> osvJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<SecurityAdvisoryRow>(
    this,
    (securityAdvisoryRow, excluded) => updateBuilder(
      securityAdvisoryRow,
      excluded,
      ({
        Expr<String>? advisoryId,
        Expr<DateTime>? publishedAt,
        Expr<DateTime>? modifiedAt,
        Expr<DateTime>? syncedAt,
        Expr<JsonValue>? osvJson,
      }) => $ForGeneratedCode.buildUpdate<SecurityAdvisoryRow>([
        advisoryId,
        publishedAt,
        modifiedAt,
        syncedAt,
        osvJson,
      ]),
    ),
  );
}

extension InsertSingleSecurityAdvisoryRowExt
    on InsertSingle<SecurityAdvisoryRow> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((securityAdvisoryRow, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<SecurityAdvisoryRow> onConflict(
    SecurityAdvisoryRowConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleSecurityAdvisoryRowExt
    on InsertOnConflictSingle<SecurityAdvisoryRow> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `securityAdvisoryRow` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<SecurityAdvisoryRow> update(
    UpdateSet<SecurityAdvisoryRow> Function(
      Expr<SecurityAdvisoryRow> securityAdvisoryRow,
      Expr<SecurityAdvisoryRow> excluded,
      UpdateSet<SecurityAdvisoryRow> Function({
        Expr<String> advisoryId,
        Expr<DateTime> publishedAt,
        Expr<DateTime> modifiedAt,
        Expr<DateTime> syncedAt,
        Expr<JsonValue> osvJson,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<SecurityAdvisoryRow>(
    this,
    (securityAdvisoryRow, excluded) => updateBuilder(
      securityAdvisoryRow,
      excluded,
      ({
        Expr<String>? advisoryId,
        Expr<DateTime>? publishedAt,
        Expr<DateTime>? modifiedAt,
        Expr<DateTime>? syncedAt,
        Expr<JsonValue>? osvJson,
      }) => $ForGeneratedCode.buildUpdate<SecurityAdvisoryRow>([
        advisoryId,
        publishedAt,
        modifiedAt,
        syncedAt,
        osvJson,
      ]),
    ),
  );
}

final class _$SecurityAdvisoryPackage extends SecurityAdvisoryPackage {
  _$SecurityAdvisoryPackage._(this.advisoryId, this.package);

  @override
  final String advisoryId;

  @override
  final String package;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'security_advisory_packages',
    columns: <String>['advisory_id', 'package'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['advisory_id', 'package'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'advisory',
        columns: ['advisory_id'],
        referencedTable: 'security_advisories',
        referencedColumns: ['advisory_id'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: null,
        sqlName: null,
        columns: ['package'],
      ),
    ],
    readRow: _$SecurityAdvisoryPackage._$fromDatabase,
  );

  static SecurityAdvisoryPackage? _$fromDatabase(RowReader row) {
    final advisoryId = row.readString();
    final package = row.readString();
    if (advisoryId == null && package == null) {
      return null;
    }
    return _$SecurityAdvisoryPackage._(advisoryId!, package!);
  }

  @override
  String toString() =>
      'SecurityAdvisoryPackage(advisoryId: "$advisoryId", package: "$package")';
}

/// Extension methods for table defined in [SecurityAdvisoryPackage].
extension TableSecurityAdvisoryPackageExt on Table<SecurityAdvisoryPackage> {
  /// Insert row into the `securityAdvisoryPackages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<SecurityAdvisoryPackage> insert({
    required Expr<String> advisoryId,
    required Expr<String> package,
  }) =>
      $ForGeneratedCode.insertInto(table: this, values: [advisoryId, package]);

  /// Insert row into the `securityAdvisoryPackages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<SecurityAdvisoryPackage> upsert({
    required Expr<String> advisoryId,
    required Expr<String> package,
  }) => insert(
    advisoryId: advisoryId,
    package: package,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Insert row into the `securityAdvisoryPackages` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<SecurityAdvisoryPackage> insertValue({
    required String advisoryId,
    required String package,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [advisoryId.asExpr, package.asExpr],
  );

  /// Insert row into the `securityAdvisoryPackages` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<SecurityAdvisoryPackage> upsertValue({
    required String advisoryId,
    required String package,
  }) => insertValue(
    advisoryId: advisoryId,
    package: package,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Bulk insert rows into the `securityAdvisoryPackages` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<SecurityAdvisoryPackage> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) advisoryId,
    required String Function(T row) package,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [advisoryId, package],
  );

  /// Delete a single row from the `securityAdvisoryPackages` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<SecurityAdvisoryPackage> delete(
    String advisoryId,
    String package,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(advisoryId, package),
    _$SecurityAdvisoryPackage._$table,
  );
}

/// Extension methods for building queries against the `securityAdvisoryPackages` table.
extension QuerySecurityAdvisoryPackageExt
    on Query<(Expr<SecurityAdvisoryPackage>,)> {
  /// Lookup a single row in `securityAdvisoryPackages` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<SecurityAdvisoryPackage>,)> byKey(
    String advisoryId,
    String package,
  ) => where(
    (securityAdvisoryPackage) =>
        securityAdvisoryPackage.advisoryId.equalsValue(advisoryId) &
        securityAdvisoryPackage.package.equalsValue(package),
  ).first;

  /// Update all rows in the `securityAdvisoryPackages` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<SecurityAdvisoryPackage> update(
    UpdateSet<SecurityAdvisoryPackage> Function(
      Expr<SecurityAdvisoryPackage> securityAdvisoryPackage,
      UpdateSet<SecurityAdvisoryPackage> Function({
        Expr<String> advisoryId,
        Expr<String> package,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<SecurityAdvisoryPackage>(
    this,
    _$SecurityAdvisoryPackage._$table,
    (securityAdvisoryPackage) => updateBuilder(
      securityAdvisoryPackage,
      ({Expr<String>? advisoryId, Expr<String>? package}) => $ForGeneratedCode
          .buildUpdate<SecurityAdvisoryPackage>([advisoryId, package]),
    ),
  );

  /// Delete all rows in the `securityAdvisoryPackages` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<SecurityAdvisoryPackage> delete() =>
      $ForGeneratedCode.delete(this, _$SecurityAdvisoryPackage._$table);
}

/// Extension methods for building point queries against the `securityAdvisoryPackages` table.
extension QuerySingleSecurityAdvisoryPackageExt
    on QuerySingle<(Expr<SecurityAdvisoryPackage>,)> {
  /// Update the row (if any) in the `securityAdvisoryPackages` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<SecurityAdvisoryPackage> update(
    UpdateSet<SecurityAdvisoryPackage> Function(
      Expr<SecurityAdvisoryPackage> securityAdvisoryPackage,
      UpdateSet<SecurityAdvisoryPackage> Function({
        Expr<String> advisoryId,
        Expr<String> package,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<SecurityAdvisoryPackage>(
    this,
    _$SecurityAdvisoryPackage._$table,
    (securityAdvisoryPackage) => updateBuilder(
      securityAdvisoryPackage,
      ({Expr<String>? advisoryId, Expr<String>? package}) => $ForGeneratedCode
          .buildUpdate<SecurityAdvisoryPackage>([advisoryId, package]),
    ),
  );

  /// Delete the row (if any) in the `securityAdvisoryPackages` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<SecurityAdvisoryPackage> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$SecurityAdvisoryPackage._$table);
}

/// Extension methods for expressions on a row in the `securityAdvisoryPackages` table.
extension ExpressionSecurityAdvisoryPackageExt
    on Expr<SecurityAdvisoryPackage> {
  Expr<String> get advisoryId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `securityAdvisories` referenced in
  /// [advisoryId].
  ///
  /// The gets the row from table `securityAdvisories` where
  /// [SecurityAdvisoryRow.advisoryId]
  /// is equal to [advisoryId].
  Expr<SecurityAdvisoryRow> get advisory => $ForGeneratedCode
      .subqueryTable(_$SecurityAdvisoryRow._$table)
      .where((r) => r.advisoryId.equalsUnlessNull(advisoryId))
      .first
      .asNotNull();
}

extension ExpressionNullableSecurityAdvisoryPackageExt
    on Expr<SecurityAdvisoryPackage?> {
  Expr<String?> get advisoryId =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `securityAdvisories` referenced in
  /// [advisoryId].
  ///
  /// The gets the row from table `securityAdvisories` where
  /// [SecurityAdvisoryRow.advisoryId]
  /// is equal to [advisoryId], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<SecurityAdvisoryRow?> get advisory => $ForGeneratedCode
      .subqueryTable(_$SecurityAdvisoryRow._$table)
      .where((r) => r.advisoryId.equalsUnlessNull(advisoryId))
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => advisoryId.isNotNull() & package.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinSecurityAdvisoryPackageSecurityAdvisoryRowExt
    on
        InnerJoin<
          (Expr<SecurityAdvisoryPackage>,),
          (Expr<SecurityAdvisoryRow>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryPackage.advisoryId] = [SecurityAdvisoryRow.advisoryId].
  Query<(Expr<SecurityAdvisoryPackage>, Expr<SecurityAdvisoryRow>)>
  usingAdvisory() => on((a, b) => b.advisoryId.equalsUnlessNull(a.advisoryId));
}

extension LeftJoinSecurityAdvisoryPackageSecurityAdvisoryRowExt
    on
        LeftJoin<
          (Expr<SecurityAdvisoryPackage>,),
          (Expr<SecurityAdvisoryRow>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryPackage.advisoryId] = [SecurityAdvisoryRow.advisoryId].
  Query<(Expr<SecurityAdvisoryPackage>, Expr<SecurityAdvisoryRow?>)>
  usingAdvisory() => on((a, b) => b.advisoryId.equalsUnlessNull(a.advisoryId));
}

extension RightJoinSecurityAdvisoryPackageSecurityAdvisoryRowExt
    on
        RightJoin<
          (Expr<SecurityAdvisoryPackage>,),
          (Expr<SecurityAdvisoryRow>,)
        > {
  /// Join using the `advisory` _foreign key_.
  ///
  /// This will match rows where [SecurityAdvisoryPackage.advisoryId] = [SecurityAdvisoryRow.advisoryId].
  Query<(Expr<SecurityAdvisoryPackage?>, Expr<SecurityAdvisoryRow>)>
  usingAdvisory() => on((a, b) => b.advisoryId.equalsUnlessNull(a.advisoryId));
}

/// `Table<SecurityAdvisoryPackage>` conflict targets for use with `.onConflict`.
enum SecurityAdvisoryPackageConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `advisoryId`, `package`.
  primaryKey(['advisory_id', 'package']);

  const SecurityAdvisoryPackageConflict(this._fields);

  final List<String> _fields;
}

extension InsertSecurityAdvisoryPackageExt on Insert<SecurityAdvisoryPackage> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((securityAdvisoryPackage, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<SecurityAdvisoryPackage> onConflict(
    SecurityAdvisoryPackageConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictSecurityAdvisoryPackageExt
    on InsertOnConflict<SecurityAdvisoryPackage> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `securityAdvisoryPackage` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<SecurityAdvisoryPackage> update(
    UpdateSet<SecurityAdvisoryPackage> Function(
      Expr<SecurityAdvisoryPackage> securityAdvisoryPackage,
      Expr<SecurityAdvisoryPackage> excluded,
      UpdateSet<SecurityAdvisoryPackage> Function({
        Expr<String> advisoryId,
        Expr<String> package,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<SecurityAdvisoryPackage>(
    this,
    (securityAdvisoryPackage, excluded) => updateBuilder(
      securityAdvisoryPackage,
      excluded,
      ({Expr<String>? advisoryId, Expr<String>? package}) => $ForGeneratedCode
          .buildUpdate<SecurityAdvisoryPackage>([advisoryId, package]),
    ),
  );
}

extension InsertSingleSecurityAdvisoryPackageExt
    on InsertSingle<SecurityAdvisoryPackage> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((securityAdvisoryPackage, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<SecurityAdvisoryPackage> onConflict(
    SecurityAdvisoryPackageConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleSecurityAdvisoryPackageExt
    on InsertOnConflictSingle<SecurityAdvisoryPackage> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `securityAdvisoryPackage` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<SecurityAdvisoryPackage> update(
    UpdateSet<SecurityAdvisoryPackage> Function(
      Expr<SecurityAdvisoryPackage> securityAdvisoryPackage,
      Expr<SecurityAdvisoryPackage> excluded,
      UpdateSet<SecurityAdvisoryPackage> Function({
        Expr<String> advisoryId,
        Expr<String> package,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<SecurityAdvisoryPackage>(
    this,
    (securityAdvisoryPackage, excluded) => updateBuilder(
      securityAdvisoryPackage,
      excluded,
      ({Expr<String>? advisoryId, Expr<String>? package}) => $ForGeneratedCode
          .buildUpdate<SecurityAdvisoryPackage>([advisoryId, package]),
    ),
  );
}

final class _$Task extends Task {
  _$Task._(
    this.runtimeVersion,
    this.package,
    this.pendingAt,
    this.lastDependencyChanged,
    this.finished,
  );

  @override
  final String runtimeVersion;

  @override
  final String package;

  @override
  final DateTime pendingAt;

  @override
  final DateTime lastDependencyChanged;

  @override
  final DateTime finished;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'tasks',
    columns: <String>[
      'runtime_version',
      'package',
      'pending_at',
      'last_dependency_changed',
      'finished',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['runtime_version', 'package'],
    unique: <List<String>>[],
    foreignKeys: [],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: 'currentFinished',
        sqlName: 'current_finished',
        columns: ['runtime_version', 'finished'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: 'currentPendingAt',
        sqlName: 'current_pending_at',
        columns: ['runtime_version', 'pending_at'],
      ),
      $ForGeneratedCode.indexDefinition(
        name: 'currentDependencyChanged',
        sqlName: 'current_dependency_changed',
        columns: ['runtime_version', 'last_dependency_changed'],
      ),
    ],
    readRow: _$Task._$fromDatabase,
  );

  static Task? _$fromDatabase(RowReader row) {
    final runtimeVersion = row.readString();
    final package = row.readString();
    final pendingAt = row.readDateTime();
    final lastDependencyChanged = row.readDateTime();
    final finished = row.readDateTime();
    if (runtimeVersion == null &&
        package == null &&
        pendingAt == null &&
        lastDependencyChanged == null &&
        finished == null) {
      return null;
    }
    return _$Task._(
      runtimeVersion!,
      package!,
      pendingAt!,
      lastDependencyChanged!,
      finished!,
    );
  }

  @override
  String toString() =>
      'Task(runtimeVersion: "$runtimeVersion", package: "$package", pendingAt: "$pendingAt", lastDependencyChanged: "$lastDependencyChanged", finished: "$finished")';
}

/// Extension methods for table defined in [Task].
extension TableTaskExt on Table<Task> {
  /// Insert row into the `tasks` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<Task> insert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<DateTime> pendingAt,
    required Expr<DateTime> lastDependencyChanged,
    required Expr<DateTime> finished,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      runtimeVersion,
      package,
      pendingAt,
      lastDependencyChanged,
      finished,
    ],
  );

  /// Insert row into the `tasks` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `pendingAt`, `lastDependencyChanged`, `finished`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<Task> upsert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<DateTime> pendingAt,
    required Expr<DateTime> lastDependencyChanged,
    required Expr<DateTime> finished,
  }) =>
      insert(
            runtimeVersion: runtimeVersion,
            package: package,
            pendingAt: pendingAt,
            lastDependencyChanged: lastDependencyChanged,
            finished: finished,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              pendingAt: excluded.pendingAt,
              lastDependencyChanged: excluded.lastDependencyChanged,
              finished: excluded.finished,
            ),
          );

  /// Insert row into the `tasks` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<Task> insertValue({
    required String runtimeVersion,
    required String package,
    required DateTime pendingAt,
    required DateTime lastDependencyChanged,
    required DateTime finished,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      runtimeVersion.asExpr,
      package.asExpr,
      pendingAt.asExpr,
      lastDependencyChanged.asExpr,
      finished.asExpr,
    ],
  );

  /// Insert row into the `tasks` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `pendingAt`, `lastDependencyChanged`, `finished`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<Task> upsertValue({
    required String runtimeVersion,
    required String package,
    required DateTime pendingAt,
    required DateTime lastDependencyChanged,
    required DateTime finished,
  }) =>
      insertValue(
            runtimeVersion: runtimeVersion,
            package: package,
            pendingAt: pendingAt,
            lastDependencyChanged: lastDependencyChanged,
            finished: finished,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              pendingAt: excluded.pendingAt,
              lastDependencyChanged: excluded.lastDependencyChanged,
              finished: excluded.finished,
            ),
          );

  /// Bulk insert rows into the `tasks` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<Task> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) runtimeVersion,
    required String Function(T row) package,
    required DateTime Function(T row) pendingAt,
    required DateTime Function(T row) lastDependencyChanged,
    required DateTime Function(T row) finished,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      runtimeVersion,
      package,
      pendingAt,
      lastDependencyChanged,
      finished,
    ],
  );

  /// Delete a single row from the `tasks` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<Task> delete(String runtimeVersion, String package) =>
      $ForGeneratedCode.deleteSingle(
        byKey(runtimeVersion, package),
        _$Task._$table,
      );
}

/// Extension methods for building queries against the `tasks` table.
extension QueryTaskExt on Query<(Expr<Task>,)> {
  /// Lookup a single row in `tasks` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<Task>,)> byKey(String runtimeVersion, String package) =>
      where(
        (task) =>
            task.runtimeVersion.equalsValue(runtimeVersion) &
            task.package.equalsValue(package),
      ).first;

  /// Update all rows in the `tasks` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<Task> update(
    UpdateSet<Task> Function(
      Expr<Task> task,
      UpdateSet<Task> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<DateTime> pendingAt,
        Expr<DateTime> lastDependencyChanged,
        Expr<DateTime> finished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<Task>(
    this,
    _$Task._$table,
    (task) => updateBuilder(
      task,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<DateTime>? pendingAt,
        Expr<DateTime>? lastDependencyChanged,
        Expr<DateTime>? finished,
      }) => $ForGeneratedCode.buildUpdate<Task>([
        runtimeVersion,
        package,
        pendingAt,
        lastDependencyChanged,
        finished,
      ]),
    ),
  );

  /// Delete all rows in the `tasks` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<Task> delete() => $ForGeneratedCode.delete(this, _$Task._$table);
}

/// Extension methods for building point queries against the `tasks` table.
extension QuerySingleTaskExt on QuerySingle<(Expr<Task>,)> {
  /// Update the row (if any) in the `tasks` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<Task> update(
    UpdateSet<Task> Function(
      Expr<Task> task,
      UpdateSet<Task> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<DateTime> pendingAt,
        Expr<DateTime> lastDependencyChanged,
        Expr<DateTime> finished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<Task>(
    this,
    _$Task._$table,
    (task) => updateBuilder(
      task,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<DateTime>? pendingAt,
        Expr<DateTime>? lastDependencyChanged,
        Expr<DateTime>? finished,
      }) => $ForGeneratedCode.buildUpdate<Task>([
        runtimeVersion,
        package,
        pendingAt,
        lastDependencyChanged,
        finished,
      ]),
    ),
  );

  /// Delete the row (if any) in the `tasks` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<Task> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$Task._$table);
}

/// Extension methods for expressions on a row in the `tasks` table.
extension ExpressionTaskExt on Expr<Task> {
  /// Runtime version this [Task] belongs to.
  Expr<String> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Next [DateTime] at which point some package version becomes pending.
  Expr<DateTime> get pendingAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// Last [DateTime] a dependency was updated.
  Expr<DateTime> get lastDependencyChanged =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The last time the a worker completed with a failure or success.
  Expr<DateTime> get finished =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `taskDependencies` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskDependency] rows,
  /// where [TaskDependency.runtimeVersion], [TaskDependency.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row.
  SubQuery<(Expr<TaskDependency>,)> get dependencies => $ForGeneratedCode
      .subqueryTable(_$TaskDependency._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );

  /// Get [SubQuery] of rows from the `taskVersions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskVersion] rows,
  /// where [TaskVersion.runtimeVersion], [TaskVersion.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row.
  SubQuery<(Expr<TaskVersion>,)> get versionRows => $ForGeneratedCode
      .subqueryTable(_$TaskVersion._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );

  /// Get [SubQuery] of rows from the `taskAbortedTokens` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskAbortedToken] rows,
  /// where [TaskAbortedToken.runtimeVersion], [TaskAbortedToken.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row.
  SubQuery<(Expr<TaskAbortedToken>,)> get abortedTokenRows => $ForGeneratedCode
      .subqueryTable(_$TaskAbortedToken._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );
}

extension ExpressionNullableTaskExt on Expr<Task?> {
  /// Runtime version this [Task] belongs to.
  Expr<String?> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Next [DateTime] at which point some package version becomes pending.
  Expr<DateTime?> get pendingAt =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.dateTime);

  /// Last [DateTime] a dependency was updated.
  Expr<DateTime?> get lastDependencyChanged =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The last time the a worker completed with a failure or success.
  Expr<DateTime?> get finished =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.dateTime);

  /// Get [SubQuery] of rows from the `taskDependencies` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskDependency] rows,
  /// where [TaskDependency.runtimeVersion], [TaskDependency.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<TaskDependency>,)> get dependencies => $ForGeneratedCode
      .subqueryTable(_$TaskDependency._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );

  /// Get [SubQuery] of rows from the `taskVersions` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskVersion] rows,
  /// where [TaskVersion.runtimeVersion], [TaskVersion.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<TaskVersion>,)> get versionRows => $ForGeneratedCode
      .subqueryTable(_$TaskVersion._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );

  /// Get [SubQuery] of rows from the `taskAbortedTokens` table which
  /// reference this row.
  ///
  /// This returns a [SubQuery] of [TaskAbortedToken] rows,
  /// where [TaskAbortedToken.runtimeVersion], [TaskAbortedToken.package]
  /// references [Task.runtimeVersion], [Task.package]
  /// in this row, if any.
  ///
  /// If this row is `NULL` the subquery is always be empty.
  SubQuery<(Expr<TaskAbortedToken>,)> get abortedTokenRows => $ForGeneratedCode
      .subqueryTable(_$TaskAbortedToken._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      );

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() => runtimeVersion.isNotNull() & package.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinTaskTaskAbortedTokenExt
    on InnerJoin<(Expr<Task>,), (Expr<TaskAbortedToken>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskAbortedToken.runtimeVersion] and [Task.package] = [TaskAbortedToken.package].
  Query<(Expr<Task>, Expr<TaskAbortedToken>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension LeftJoinTaskTaskAbortedTokenExt
    on LeftJoin<(Expr<Task>,), (Expr<TaskAbortedToken>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskAbortedToken.runtimeVersion] and [Task.package] = [TaskAbortedToken.package].
  Query<(Expr<Task>, Expr<TaskAbortedToken?>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension RightJoinTaskTaskAbortedTokenExt
    on RightJoin<(Expr<Task>,), (Expr<TaskAbortedToken>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskAbortedToken.runtimeVersion] and [Task.package] = [TaskAbortedToken.package].
  Query<(Expr<Task?>, Expr<TaskAbortedToken>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension InnerJoinTaskTaskDependencyExt
    on InnerJoin<(Expr<Task>,), (Expr<TaskDependency>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskDependency.runtimeVersion] and [Task.package] = [TaskDependency.package].
  Query<(Expr<Task>, Expr<TaskDependency>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension LeftJoinTaskTaskDependencyExt
    on LeftJoin<(Expr<Task>,), (Expr<TaskDependency>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskDependency.runtimeVersion] and [Task.package] = [TaskDependency.package].
  Query<(Expr<Task>, Expr<TaskDependency?>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension RightJoinTaskTaskDependencyExt
    on RightJoin<(Expr<Task>,), (Expr<TaskDependency>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskDependency.runtimeVersion] and [Task.package] = [TaskDependency.package].
  Query<(Expr<Task?>, Expr<TaskDependency>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension InnerJoinTaskTaskVersionExt
    on InnerJoin<(Expr<Task>,), (Expr<TaskVersion>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskVersion.runtimeVersion] and [Task.package] = [TaskVersion.package].
  Query<(Expr<Task>, Expr<TaskVersion>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension LeftJoinTaskTaskVersionExt
    on LeftJoin<(Expr<Task>,), (Expr<TaskVersion>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskVersion.runtimeVersion] and [Task.package] = [TaskVersion.package].
  Query<(Expr<Task>, Expr<TaskVersion?>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

extension RightJoinTaskTaskVersionExt
    on RightJoin<(Expr<Task>,), (Expr<TaskVersion>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [Task.runtimeVersion] = [TaskVersion.runtimeVersion] and [Task.package] = [TaskVersion.package].
  Query<(Expr<Task?>, Expr<TaskVersion>)> usingTask() => on(
    (a, b) =>
        a.runtimeVersion.equalsUnlessNull(b.runtimeVersion) &
        a.package.equalsUnlessNull(b.package),
  );
}

/// `Table<Task>` conflict targets for use with `.onConflict`.
enum TaskConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `runtimeVersion`, `package`.
  primaryKey(['runtime_version', 'package']);

  const TaskConflict(this._fields);

  final List<String> _fields;
}

extension InsertTaskExt on Insert<Task> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((task, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<Task> onConflict(TaskConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictTaskExt on InsertOnConflict<Task> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `task` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<Task> update(
    UpdateSet<Task> Function(
      Expr<Task> task,
      Expr<Task> excluded,
      UpdateSet<Task> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<DateTime> pendingAt,
        Expr<DateTime> lastDependencyChanged,
        Expr<DateTime> finished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<Task>(
    this,
    (task, excluded) => updateBuilder(
      task,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<DateTime>? pendingAt,
        Expr<DateTime>? lastDependencyChanged,
        Expr<DateTime>? finished,
      }) => $ForGeneratedCode.buildUpdate<Task>([
        runtimeVersion,
        package,
        pendingAt,
        lastDependencyChanged,
        finished,
      ]),
    ),
  );
}

extension InsertSingleTaskExt on InsertSingle<Task> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((task, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<Task> onConflict(TaskConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleTaskExt on InsertOnConflictSingle<Task> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `task` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<Task> update(
    UpdateSet<Task> Function(
      Expr<Task> task,
      Expr<Task> excluded,
      UpdateSet<Task> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<DateTime> pendingAt,
        Expr<DateTime> lastDependencyChanged,
        Expr<DateTime> finished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<Task>(
    this,
    (task, excluded) => updateBuilder(
      task,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<DateTime>? pendingAt,
        Expr<DateTime>? lastDependencyChanged,
        Expr<DateTime>? finished,
      }) => $ForGeneratedCode.buildUpdate<Task>([
        runtimeVersion,
        package,
        pendingAt,
        lastDependencyChanged,
        finished,
      ]),
    ),
  );
}

final class _$TaskDependency extends TaskDependency {
  _$TaskDependency._(this.runtimeVersion, this.package, this.dependency);

  @override
  final String runtimeVersion;

  @override
  final String package;

  @override
  final String dependency;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'task_dependencies',
    columns: <String>['runtime_version', 'package', 'dependency'],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['runtime_version', 'package', 'dependency'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'task',
        columns: ['runtime_version', 'package'],
        referencedTable: 'tasks',
        referencedColumns: ['runtime_version', 'package'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [
      $ForGeneratedCode.indexDefinition(
        name: 'dependentPackages',
        sqlName: 'dependent_packages',
        columns: ['dependency', 'runtime_version', 'package'],
      ),
    ],
    readRow: _$TaskDependency._$fromDatabase,
  );

  static TaskDependency? _$fromDatabase(RowReader row) {
    final runtimeVersion = row.readString();
    final package = row.readString();
    final dependency = row.readString();
    if (runtimeVersion == null && package == null && dependency == null) {
      return null;
    }
    return _$TaskDependency._(runtimeVersion!, package!, dependency!);
  }

  @override
  String toString() =>
      'TaskDependency(runtimeVersion: "$runtimeVersion", package: "$package", dependency: "$dependency")';
}

/// Extension methods for table defined in [TaskDependency].
extension TableTaskDependencyExt on Table<TaskDependency> {
  /// Insert row into the `taskDependencies` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskDependency> insert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> dependency,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [runtimeVersion, package, dependency],
  );

  /// Insert row into the `taskDependencies` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskDependency> upsert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> dependency,
  }) => insert(
    runtimeVersion: runtimeVersion,
    package: package,
    dependency: dependency,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Insert row into the `taskDependencies` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskDependency> insertValue({
    required String runtimeVersion,
    required String package,
    required String dependency,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [runtimeVersion.asExpr, package.asExpr, dependency.asExpr],
  );

  /// Insert row into the `taskDependencies` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// nothing, as all fields are part of the _primary key_,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskDependency> upsertValue({
    required String runtimeVersion,
    required String package,
    required String dependency,
  }) => insertValue(
    runtimeVersion: runtimeVersion,
    package: package,
    dependency: dependency,
  ).onConflict(.primaryKey).update((_, excluded, set) => set());

  /// Bulk insert rows into the `taskDependencies` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<TaskDependency> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) runtimeVersion,
    required String Function(T row) package,
    required String Function(T row) dependency,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [runtimeVersion, package, dependency],
  );

  /// Delete a single row from the `taskDependencies` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<TaskDependency> delete(
    String runtimeVersion,
    String package,
    String dependency,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(runtimeVersion, package, dependency),
    _$TaskDependency._$table,
  );
}

/// Extension methods for building queries against the `taskDependencies` table.
extension QueryTaskDependencyExt on Query<(Expr<TaskDependency>,)> {
  /// Lookup a single row in `taskDependencies` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<TaskDependency>,)> byKey(
    String runtimeVersion,
    String package,
    String dependency,
  ) => where(
    (taskDependency) =>
        taskDependency.runtimeVersion.equalsValue(runtimeVersion) &
        taskDependency.package.equalsValue(package) &
        taskDependency.dependency.equalsValue(dependency),
  ).first;

  /// Update all rows in the `taskDependencies` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<TaskDependency> update(
    UpdateSet<TaskDependency> Function(
      Expr<TaskDependency> taskDependency,
      UpdateSet<TaskDependency> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> dependency,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<TaskDependency>(
    this,
    _$TaskDependency._$table,
    (taskDependency) => updateBuilder(
      taskDependency,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? dependency,
      }) => $ForGeneratedCode.buildUpdate<TaskDependency>([
        runtimeVersion,
        package,
        dependency,
      ]),
    ),
  );

  /// Delete all rows in the `taskDependencies` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<TaskDependency> delete() =>
      $ForGeneratedCode.delete(this, _$TaskDependency._$table);
}

/// Extension methods for building point queries against the `taskDependencies` table.
extension QuerySingleTaskDependencyExt on QuerySingle<(Expr<TaskDependency>,)> {
  /// Update the row (if any) in the `taskDependencies` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<TaskDependency> update(
    UpdateSet<TaskDependency> Function(
      Expr<TaskDependency> taskDependency,
      UpdateSet<TaskDependency> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> dependency,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<TaskDependency>(
    this,
    _$TaskDependency._$table,
    (taskDependency) => updateBuilder(
      taskDependency,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? dependency,
      }) => $ForGeneratedCode.buildUpdate<TaskDependency>([
        runtimeVersion,
        package,
        dependency,
      ]),
    ),
  );

  /// Delete the row (if any) in the `taskDependencies` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<TaskDependency> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$TaskDependency._$table);
}

/// Extension methods for expressions on a row in the `taskDependencies` table.
extension ExpressionTaskDependencyExt on Expr<TaskDependency> {
  Expr<String> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Name of a package that is either a direct or transitive dependency of
  /// [package].
  Expr<String> get dependency =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package].
  Expr<Task> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first
      .asNotNull();
}

extension ExpressionNullableTaskDependencyExt on Expr<TaskDependency?> {
  Expr<String?> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  /// Name of a package that is either a direct or transitive dependency of
  /// [package].
  Expr<String?> get dependency =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<Task?> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() =>
      runtimeVersion.isNotNull() & package.isNotNull() & dependency.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinTaskDependencyTaskExt
    on InnerJoin<(Expr<TaskDependency>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskDependency.runtimeVersion] = [Task.runtimeVersion] and [TaskDependency.package] = [Task.package].
  Query<(Expr<TaskDependency>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension LeftJoinTaskDependencyTaskExt
    on LeftJoin<(Expr<TaskDependency>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskDependency.runtimeVersion] = [Task.runtimeVersion] and [TaskDependency.package] = [Task.package].
  Query<(Expr<TaskDependency>, Expr<Task?>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension RightJoinTaskDependencyTaskExt
    on RightJoin<(Expr<TaskDependency>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskDependency.runtimeVersion] = [Task.runtimeVersion] and [TaskDependency.package] = [Task.package].
  Query<(Expr<TaskDependency?>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

/// `Table<TaskDependency>` conflict targets for use with `.onConflict`.
enum TaskDependencyConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `runtimeVersion`, `package`, `dependency`.
  primaryKey(['runtime_version', 'package', 'dependency']);

  const TaskDependencyConflict(this._fields);

  final List<String> _fields;
}

extension InsertTaskDependencyExt on Insert<TaskDependency> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskDependency, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<TaskDependency> onConflict(TaskDependencyConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictTaskDependencyExt
    on InsertOnConflict<TaskDependency> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskDependency` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<TaskDependency> update(
    UpdateSet<TaskDependency> Function(
      Expr<TaskDependency> taskDependency,
      Expr<TaskDependency> excluded,
      UpdateSet<TaskDependency> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> dependency,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<TaskDependency>(
    this,
    (taskDependency, excluded) => updateBuilder(
      taskDependency,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? dependency,
      }) => $ForGeneratedCode.buildUpdate<TaskDependency>([
        runtimeVersion,
        package,
        dependency,
      ]),
    ),
  );
}

extension InsertSingleTaskDependencyExt on InsertSingle<TaskDependency> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskDependency, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<TaskDependency> onConflict(
    TaskDependencyConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleTaskDependencyExt
    on InsertOnConflictSingle<TaskDependency> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskDependency` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<TaskDependency> update(
    UpdateSet<TaskDependency> Function(
      Expr<TaskDependency> taskDependency,
      Expr<TaskDependency> excluded,
      UpdateSet<TaskDependency> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> dependency,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<TaskDependency>(
    this,
    (taskDependency, excluded) => updateBuilder(
      taskDependency,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? dependency,
      }) => $ForGeneratedCode.buildUpdate<TaskDependency>([
        runtimeVersion,
        package,
        dependency,
      ]),
    ),
  );
}

final class _$TaskVersion extends TaskVersion {
  _$TaskVersion._(
    this.runtimeVersion,
    this.package,
    this.version,
    this.scheduledAt,
    this.attempts,
    this.workerZone,
    this.workerInstance,
    this.workerToken,
    this.hasDocs,
    this.hasPana,
    this.isFinished,
  );

  @override
  final String runtimeVersion;

  @override
  final String package;

  @override
  final String version;

  @override
  final DateTime scheduledAt;

  @override
  final int attempts;

  @override
  final String? workerZone;

  @override
  final String? workerInstance;

  @override
  final String? workerToken;

  @override
  final bool hasDocs;

  @override
  final bool hasPana;

  @override
  final bool isFinished;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'task_versions',
    columns: <String>[
      'runtime_version',
      'package',
      'version',
      'scheduled_at',
      'attempts',
      'worker_zone',
      'worker_instance',
      'worker_token',
      'has_docs',
      'has_pana',
      'is_finished',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.integer,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: false,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.boolean,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['runtime_version', 'package', 'version'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'task',
        columns: ['runtime_version', 'package'],
        referencedTable: 'tasks',
        referencedColumns: ['runtime_version', 'package'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [],
    readRow: _$TaskVersion._$fromDatabase,
  );

  static TaskVersion? _$fromDatabase(RowReader row) {
    final runtimeVersion = row.readString();
    final package = row.readString();
    final version = row.readString();
    final scheduledAt = row.readDateTime();
    final attempts = row.readInt();
    final workerZone = row.readString();
    final workerInstance = row.readString();
    final workerToken = row.readString();
    final hasDocs = row.readBool();
    final hasPana = row.readBool();
    final isFinished = row.readBool();
    if (runtimeVersion == null &&
        package == null &&
        version == null &&
        scheduledAt == null &&
        attempts == null &&
        workerZone == null &&
        workerInstance == null &&
        workerToken == null &&
        hasDocs == null &&
        hasPana == null &&
        isFinished == null) {
      return null;
    }
    return _$TaskVersion._(
      runtimeVersion!,
      package!,
      version!,
      scheduledAt!,
      attempts!,
      workerZone,
      workerInstance,
      workerToken,
      hasDocs!,
      hasPana!,
      isFinished!,
    );
  }

  @override
  String toString() =>
      'TaskVersion(runtimeVersion: "$runtimeVersion", package: "$package", version: "$version", scheduledAt: "$scheduledAt", attempts: "$attempts", workerZone: "$workerZone", workerInstance: "$workerInstance", workerToken: "$workerToken", hasDocs: "$hasDocs", hasPana: "$hasPana", isFinished: "$isFinished")';
}

/// Extension methods for table defined in [TaskVersion].
extension TableTaskVersionExt on Table<TaskVersion> {
  /// Insert row into the `taskVersions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskVersion> insert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> version,
    required Expr<DateTime> scheduledAt,
    required Expr<int> attempts,
    Expr<String?>? workerZone,
    Expr<String?>? workerInstance,
    Expr<String?>? workerToken,
    required Expr<bool> hasDocs,
    required Expr<bool> hasPana,
    required Expr<bool> isFinished,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      runtimeVersion,
      package,
      version,
      scheduledAt,
      attempts,
      workerZone,
      workerInstance,
      workerToken,
      hasDocs,
      hasPana,
      isFinished,
    ],
  );

  /// Insert row into the `taskVersions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `scheduledAt`, `attempts`, `workerZone`, `workerInstance`, `workerToken`, `hasDocs`, `hasPana`, `isFinished`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskVersion> upsert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> version,
    required Expr<DateTime> scheduledAt,
    required Expr<int> attempts,
    Expr<String?>? workerZone,
    Expr<String?>? workerInstance,
    Expr<String?>? workerToken,
    required Expr<bool> hasDocs,
    required Expr<bool> hasPana,
    required Expr<bool> isFinished,
  }) =>
      insert(
            runtimeVersion: runtimeVersion,
            package: package,
            version: version,
            scheduledAt: scheduledAt,
            attempts: attempts,
            workerZone: workerZone,
            workerInstance: workerInstance,
            workerToken: workerToken,
            hasDocs: hasDocs,
            hasPana: hasPana,
            isFinished: isFinished,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              scheduledAt: excluded.scheduledAt,
              attempts: excluded.attempts,
              workerZone: excluded.workerZone,
              workerInstance: excluded.workerInstance,
              workerToken: excluded.workerToken,
              hasDocs: excluded.hasDocs,
              hasPana: excluded.hasPana,
              isFinished: excluded.isFinished,
            ),
          );

  /// Insert row into the `taskVersions` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskVersion> insertValue({
    required String runtimeVersion,
    required String package,
    required String version,
    required DateTime scheduledAt,
    required int attempts,
    String? workerZone,
    String? workerInstance,
    String? workerToken,
    required bool hasDocs,
    required bool hasPana,
    required bool isFinished,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      runtimeVersion.asExpr,
      package.asExpr,
      version.asExpr,
      scheduledAt.asExpr,
      attempts.asExpr,
      workerZone.asExpr,
      workerInstance.asExpr,
      workerToken.asExpr,
      hasDocs.asExpr,
      hasPana.asExpr,
      isFinished.asExpr,
    ],
  );

  /// Insert row into the `taskVersions` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `scheduledAt`, `attempts`, `workerZone`, `workerInstance`, `workerToken`, `hasDocs`, `hasPana`, `isFinished`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskVersion> upsertValue({
    required String runtimeVersion,
    required String package,
    required String version,
    required DateTime scheduledAt,
    required int attempts,
    String? workerZone,
    String? workerInstance,
    String? workerToken,
    required bool hasDocs,
    required bool hasPana,
    required bool isFinished,
  }) =>
      insertValue(
            runtimeVersion: runtimeVersion,
            package: package,
            version: version,
            scheduledAt: scheduledAt,
            attempts: attempts,
            workerZone: workerZone,
            workerInstance: workerInstance,
            workerToken: workerToken,
            hasDocs: hasDocs,
            hasPana: hasPana,
            isFinished: isFinished,
          )
          .onConflict(.primaryKey)
          .update(
            (_, excluded, set) => set(
              scheduledAt: excluded.scheduledAt,
              attempts: excluded.attempts,
              workerZone: excluded.workerZone,
              workerInstance: excluded.workerInstance,
              workerToken: excluded.workerToken,
              hasDocs: excluded.hasDocs,
              hasPana: excluded.hasPana,
              isFinished: excluded.isFinished,
            ),
          );

  /// Bulk insert rows into the `taskVersions` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<TaskVersion> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) runtimeVersion,
    required String Function(T row) package,
    required String Function(T row) version,
    required DateTime Function(T row) scheduledAt,
    required int Function(T row) attempts,
    String? Function(T row)? workerZone,
    String? Function(T row)? workerInstance,
    String? Function(T row)? workerToken,
    required bool Function(T row) hasDocs,
    required bool Function(T row) hasPana,
    required bool Function(T row) isFinished,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [
      runtimeVersion,
      package,
      version,
      scheduledAt,
      attempts,
      workerZone,
      workerInstance,
      workerToken,
      hasDocs,
      hasPana,
      isFinished,
    ],
  );

  /// Delete a single row from the `taskVersions` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<TaskVersion> delete(
    String runtimeVersion,
    String package,
    String version,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(runtimeVersion, package, version),
    _$TaskVersion._$table,
  );
}

/// Extension methods for building queries against the `taskVersions` table.
extension QueryTaskVersionExt on Query<(Expr<TaskVersion>,)> {
  /// Lookup a single row in `taskVersions` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<TaskVersion>,)> byKey(
    String runtimeVersion,
    String package,
    String version,
  ) => where(
    (taskVersion) =>
        taskVersion.runtimeVersion.equalsValue(runtimeVersion) &
        taskVersion.package.equalsValue(package) &
        taskVersion.version.equalsValue(version),
  ).first;

  /// Update all rows in the `taskVersions` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<TaskVersion> update(
    UpdateSet<TaskVersion> Function(
      Expr<TaskVersion> taskVersion,
      UpdateSet<TaskVersion> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> scheduledAt,
        Expr<int> attempts,
        Expr<String?> workerZone,
        Expr<String?> workerInstance,
        Expr<String?> workerToken,
        Expr<bool> hasDocs,
        Expr<bool> hasPana,
        Expr<bool> isFinished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<TaskVersion>(
    this,
    _$TaskVersion._$table,
    (taskVersion) => updateBuilder(
      taskVersion,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? scheduledAt,
        Expr<int>? attempts,
        Expr<String?>? workerZone,
        Expr<String?>? workerInstance,
        Expr<String?>? workerToken,
        Expr<bool>? hasDocs,
        Expr<bool>? hasPana,
        Expr<bool>? isFinished,
      }) => $ForGeneratedCode.buildUpdate<TaskVersion>([
        runtimeVersion,
        package,
        version,
        scheduledAt,
        attempts,
        workerZone,
        workerInstance,
        workerToken,
        hasDocs,
        hasPana,
        isFinished,
      ]),
    ),
  );

  /// Delete all rows in the `taskVersions` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<TaskVersion> delete() =>
      $ForGeneratedCode.delete(this, _$TaskVersion._$table);
}

/// Extension methods for building point queries against the `taskVersions` table.
extension QuerySingleTaskVersionExt on QuerySingle<(Expr<TaskVersion>,)> {
  /// Update the row (if any) in the `taskVersions` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<TaskVersion> update(
    UpdateSet<TaskVersion> Function(
      Expr<TaskVersion> taskVersion,
      UpdateSet<TaskVersion> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> scheduledAt,
        Expr<int> attempts,
        Expr<String?> workerZone,
        Expr<String?> workerInstance,
        Expr<String?> workerToken,
        Expr<bool> hasDocs,
        Expr<bool> hasPana,
        Expr<bool> isFinished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<TaskVersion>(
    this,
    _$TaskVersion._$table,
    (taskVersion) => updateBuilder(
      taskVersion,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? scheduledAt,
        Expr<int>? attempts,
        Expr<String?>? workerZone,
        Expr<String?>? workerInstance,
        Expr<String?>? workerToken,
        Expr<bool>? hasDocs,
        Expr<bool>? hasPana,
        Expr<bool>? isFinished,
      }) => $ForGeneratedCode.buildUpdate<TaskVersion>([
        runtimeVersion,
        package,
        version,
        scheduledAt,
        attempts,
        workerZone,
        workerInstance,
        workerToken,
        hasDocs,
        hasPana,
        isFinished,
      ]),
    ),
  );

  /// Delete the row (if any) in the `taskVersions` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<TaskVersion> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$TaskVersion._$table);
}

/// Extension methods for expressions on a row in the `taskVersions` table.
extension ExpressionTaskVersionExt on Expr<TaskVersion> {
  Expr<String> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String> get version =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The last time when this was scheduled for analysis.
  Expr<DateTime> get scheduledAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The number of attempts to schedule the package version for analysis.
  ///
  /// It gets increased every time an attempt is made, 0 means no schedule happened yet.
  Expr<int> get attempts =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.integer);

  /// Name of the zone in which the instance analysing this package version is
  /// running.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerZone =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Name of the instance analysing this package version.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerInstance =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// Secret token (UUIDv4) used for authenticating worker requests.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerToken =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// True, if dartdoc documentation is available.
  Expr<bool> get hasDocs =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.boolean);

  /// True, if pana summary is available.
  Expr<bool> get hasPana =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.boolean);

  /// True, if results have been previously reported on this version.
  Expr<bool> get isFinished =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.boolean);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package].
  Expr<Task> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first
      .asNotNull();
}

extension ExpressionNullableTaskVersionExt on Expr<TaskVersion?> {
  Expr<String?> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get version =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  /// The last time when this was scheduled for analysis.
  Expr<DateTime?> get scheduledAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// The number of attempts to schedule the package version for analysis.
  ///
  /// It gets increased every time an attempt is made, 0 means no schedule happened yet.
  Expr<int?> get attempts =>
      $ForGeneratedCode.field(this, 4, $ForGeneratedCode.integer);

  /// Name of the zone in which the instance analysing this package version is
  /// running.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerZone =>
      $ForGeneratedCode.field(this, 5, $ForGeneratedCode.text);

  /// Name of the instance analysing this package version.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerInstance =>
      $ForGeneratedCode.field(this, 6, $ForGeneratedCode.text);

  /// Secret token (UUIDv4) used for authenticating worker requests.
  ///
  /// It is filled only when an active attempt is running, `null` otherwise.
  Expr<String?> get workerToken =>
      $ForGeneratedCode.field(this, 7, $ForGeneratedCode.text);

  /// True, if dartdoc documentation is available.
  Expr<bool?> get hasDocs =>
      $ForGeneratedCode.field(this, 8, $ForGeneratedCode.boolean);

  /// True, if pana summary is available.
  Expr<bool?> get hasPana =>
      $ForGeneratedCode.field(this, 9, $ForGeneratedCode.boolean);

  /// True, if results have been previously reported on this version.
  Expr<bool?> get isFinished =>
      $ForGeneratedCode.field(this, 10, $ForGeneratedCode.boolean);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<Task?> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() =>
      runtimeVersion.isNotNull() & package.isNotNull() & version.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinTaskVersionTaskExt
    on InnerJoin<(Expr<TaskVersion>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskVersion.runtimeVersion] = [Task.runtimeVersion] and [TaskVersion.package] = [Task.package].
  Query<(Expr<TaskVersion>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension LeftJoinTaskVersionTaskExt
    on LeftJoin<(Expr<TaskVersion>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskVersion.runtimeVersion] = [Task.runtimeVersion] and [TaskVersion.package] = [Task.package].
  Query<(Expr<TaskVersion>, Expr<Task?>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension RightJoinTaskVersionTaskExt
    on RightJoin<(Expr<TaskVersion>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskVersion.runtimeVersion] = [Task.runtimeVersion] and [TaskVersion.package] = [Task.package].
  Query<(Expr<TaskVersion?>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

/// `Table<TaskVersion>` conflict targets for use with `.onConflict`.
enum TaskVersionConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `runtimeVersion`, `package`, `version`.
  primaryKey(['runtime_version', 'package', 'version']);

  const TaskVersionConflict(this._fields);

  final List<String> _fields;
}

extension InsertTaskVersionExt on Insert<TaskVersion> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskVersion, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<TaskVersion> onConflict(TaskVersionConflict target) =>
      $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictTaskVersionExt on InsertOnConflict<TaskVersion> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskVersion` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<TaskVersion> update(
    UpdateSet<TaskVersion> Function(
      Expr<TaskVersion> taskVersion,
      Expr<TaskVersion> excluded,
      UpdateSet<TaskVersion> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> scheduledAt,
        Expr<int> attempts,
        Expr<String?> workerZone,
        Expr<String?> workerInstance,
        Expr<String?> workerToken,
        Expr<bool> hasDocs,
        Expr<bool> hasPana,
        Expr<bool> isFinished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<TaskVersion>(
    this,
    (taskVersion, excluded) => updateBuilder(
      taskVersion,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? scheduledAt,
        Expr<int>? attempts,
        Expr<String?>? workerZone,
        Expr<String?>? workerInstance,
        Expr<String?>? workerToken,
        Expr<bool>? hasDocs,
        Expr<bool>? hasPana,
        Expr<bool>? isFinished,
      }) => $ForGeneratedCode.buildUpdate<TaskVersion>([
        runtimeVersion,
        package,
        version,
        scheduledAt,
        attempts,
        workerZone,
        workerInstance,
        workerToken,
        hasDocs,
        hasPana,
        isFinished,
      ]),
    ),
  );
}

extension InsertSingleTaskVersionExt on InsertSingle<TaskVersion> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskVersion, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<TaskVersion> onConflict(TaskVersionConflict target) =>
      $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleTaskVersionExt
    on InsertOnConflictSingle<TaskVersion> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskVersion` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<TaskVersion> update(
    UpdateSet<TaskVersion> Function(
      Expr<TaskVersion> taskVersion,
      Expr<TaskVersion> excluded,
      UpdateSet<TaskVersion> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> version,
        Expr<DateTime> scheduledAt,
        Expr<int> attempts,
        Expr<String?> workerZone,
        Expr<String?> workerInstance,
        Expr<String?> workerToken,
        Expr<bool> hasDocs,
        Expr<bool> hasPana,
        Expr<bool> isFinished,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<TaskVersion>(
    this,
    (taskVersion, excluded) => updateBuilder(
      taskVersion,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? version,
        Expr<DateTime>? scheduledAt,
        Expr<int>? attempts,
        Expr<String?>? workerZone,
        Expr<String?>? workerInstance,
        Expr<String?>? workerToken,
        Expr<bool>? hasDocs,
        Expr<bool>? hasPana,
        Expr<bool>? isFinished,
      }) => $ForGeneratedCode.buildUpdate<TaskVersion>([
        runtimeVersion,
        package,
        version,
        scheduledAt,
        attempts,
        workerZone,
        workerInstance,
        workerToken,
        hasDocs,
        hasPana,
        isFinished,
      ]),
    ),
  );
}

final class _$TaskAbortedToken extends TaskAbortedToken {
  _$TaskAbortedToken._(
    this.runtimeVersion,
    this.package,
    this.workerToken,
    this.expiresAt,
  );

  @override
  final String runtimeVersion;

  @override
  final String package;

  @override
  final String workerToken;

  @override
  final DateTime expiresAt;

  static final _$table = $ForGeneratedCode.tableDefinition(
    tableName: 'task_aborted_tokens',
    columns: <String>[
      'runtime_version',
      'package',
      'worker_token',
      'expires_at',
    ],
    columnInfo: [
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.text,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
      $ForGeneratedCode.columnDefinition(
        type: $ForGeneratedCode.dateTime,
        isNotNull: true,
        defaultValue: null,
        autoIncrement: false,
        overrides: [],
      ),
    ],
    primaryKey: <String>['runtime_version', 'package', 'worker_token'],
    unique: <List<String>>[],
    foreignKeys: [
      $ForGeneratedCode.foreignKeyDefinition(
        name: 'task',
        columns: ['runtime_version', 'package'],
        referencedTable: 'tasks',
        referencedColumns: ['runtime_version', 'package'],
        onDelete: .cascade,
        onUpdate: .cascade,
      ),
    ],
    indexes: [],
    readRow: _$TaskAbortedToken._$fromDatabase,
  );

  static TaskAbortedToken? _$fromDatabase(RowReader row) {
    final runtimeVersion = row.readString();
    final package = row.readString();
    final workerToken = row.readString();
    final expiresAt = row.readDateTime();
    if (runtimeVersion == null &&
        package == null &&
        workerToken == null &&
        expiresAt == null) {
      return null;
    }
    return _$TaskAbortedToken._(
      runtimeVersion!,
      package!,
      workerToken!,
      expiresAt!,
    );
  }

  @override
  String toString() =>
      'TaskAbortedToken(runtimeVersion: "$runtimeVersion", package: "$package", workerToken: "$workerToken", expiresAt: "$expiresAt")';
}

/// Extension methods for table defined in [TaskAbortedToken].
extension TableTaskAbortedTokenExt on Table<TaskAbortedToken> {
  /// Insert row into the `taskAbortedTokens` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskAbortedToken> insert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> workerToken,
    required Expr<DateTime> expiresAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [runtimeVersion, package, workerToken, expiresAt],
  );

  /// Insert row into the `taskAbortedTokens` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insert(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `expiresAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskAbortedToken> upsert({
    required Expr<String> runtimeVersion,
    required Expr<String> package,
    required Expr<String> workerToken,
    required Expr<DateTime> expiresAt,
  }) =>
      insert(
            runtimeVersion: runtimeVersion,
            package: package,
            workerToken: workerToken,
            expiresAt: expiresAt,
          )
          .onConflict(.primaryKey)
          .update((_, excluded, set) => set(expiresAt: excluded.expiresAt));

  /// Insert row into the `taskAbortedTokens` table.
  ///
  /// Returns a [InsertSingle] statement on which `.execute` must be
  /// called for the row to be inserted.
  InsertSingle<TaskAbortedToken> insertValue({
    required String runtimeVersion,
    required String package,
    required String workerToken,
    required DateTime expiresAt,
  }) => $ForGeneratedCode.insertInto(
    table: this,
    values: [
      runtimeVersion.asExpr,
      package.asExpr,
      workerToken.asExpr,
      expiresAt.asExpr,
    ],
  );

  /// Insert row into the `taskAbortedTokens` table, or update the
  /// existing row if it conflicts with the _primary key_.
  ///
  /// This is a shorthand for calling `.insertValue(...)` followed by
  /// `.onConflict(.primaryKey)` and `.update(...)` to overwrite
  /// the fields `expiresAt`,
  /// with the values given, leaving the _primary key_ untouched.
  ///
  /// Returns an [UpsertSingle] statement on which `.execute()` must be
  /// called for the row to be inserted or updated.
  UpsertSingle<TaskAbortedToken> upsertValue({
    required String runtimeVersion,
    required String package,
    required String workerToken,
    required DateTime expiresAt,
  }) =>
      insertValue(
            runtimeVersion: runtimeVersion,
            package: package,
            workerToken: workerToken,
            expiresAt: expiresAt,
          )
          .onConflict(.primaryKey)
          .update((_, excluded, set) => set(expiresAt: excluded.expiresAt));

  /// Bulk insert rows into the `taskAbortedTokens` table.
  ///
  /// This method takes an `Iterable<T>` and requires that you provide
  /// a _mapping function_ from `T` to each column to be inserted.
  ///
  /// If a mapping function is omitted, the _default value_ will be
  /// inserted, or `NULL` if column is nullable and as no default value.
  /// To explicitely insert `NULL`, use a _mapping function_ that maps
  /// `T` to `null`.
  ///
  /// > [!NOTE]
  /// > This method aims utilize database specific bulk insertion logic
  /// > to ensure good performance. Database adapters may pipeline bulk
  /// > insertions through multiple statements inside a transaction.
  ///
  /// Returns a [Insert] statement on which `.execute` must be
  /// called for the rows to be inserted.
  Insert<TaskAbortedToken> insertValuesMapped<T>(
    Iterable<T> rows, {
    required String Function(T row) runtimeVersion,
    required String Function(T row) package,
    required String Function(T row) workerToken,
    required DateTime Function(T row) expiresAt,
  }) => $ForGeneratedCode.insertValuesMapped(
    table: this,
    rows: rows,
    mappings: [runtimeVersion, package, workerToken, expiresAt],
  );

  /// Delete a single row from the `taskAbortedTokens` table, specified by
  /// _primary key_.
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be
  /// called for the row to be deleted.
  ///
  /// To delete multiple rows, using `.where()` to filter which rows
  /// should be deleted. If you wish to delete all rows, use
  /// `.where((_) => toExpr(true)).delete()`.
  DeleteSingle<TaskAbortedToken> delete(
    String runtimeVersion,
    String package,
    String workerToken,
  ) => $ForGeneratedCode.deleteSingle(
    byKey(runtimeVersion, package, workerToken),
    _$TaskAbortedToken._$table,
  );
}

/// Extension methods for building queries against the `taskAbortedTokens` table.
extension QueryTaskAbortedTokenExt on Query<(Expr<TaskAbortedToken>,)> {
  /// Lookup a single row in `taskAbortedTokens` table using the _primary key_.
  ///
  /// Returns a [QuerySingle] object, which returns at-most one row,
  /// when `.fetch()` is called.
  QuerySingle<(Expr<TaskAbortedToken>,)> byKey(
    String runtimeVersion,
    String package,
    String workerToken,
  ) => where(
    (taskAbortedToken) =>
        taskAbortedToken.runtimeVersion.equalsValue(runtimeVersion) &
        taskAbortedToken.package.equalsValue(package) &
        taskAbortedToken.workerToken.equalsValue(workerToken),
  ).first;

  /// Update all rows in the `taskAbortedTokens` table matching this [Query].
  ///
  /// The changes to be applied to each row matching this [Query] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [Update] statement on which `.execute()` must be called
  /// for the rows to be updated.
  ///
  /// **Example:** decrementing `1` from the `value` field for each row
  /// where `value > 0`.
  /// ```dart
  /// await db.mytable
  ///   .where((row) => row.value > toExpr(0))
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  Update<TaskAbortedToken> update(
    UpdateSet<TaskAbortedToken> Function(
      Expr<TaskAbortedToken> taskAbortedToken,
      UpdateSet<TaskAbortedToken> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> workerToken,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.update<TaskAbortedToken>(
    this,
    _$TaskAbortedToken._$table,
    (taskAbortedToken) => updateBuilder(
      taskAbortedToken,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? workerToken,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<TaskAbortedToken>([
        runtimeVersion,
        package,
        workerToken,
        expiresAt,
      ]),
    ),
  );

  /// Delete all rows in the `taskAbortedTokens` table matching this [Query].
  ///
  /// Returns a [Delete] statement on which `.execute()` must be called
  /// for the rows to be deleted.
  Delete<TaskAbortedToken> delete() =>
      $ForGeneratedCode.delete(this, _$TaskAbortedToken._$table);
}

/// Extension methods for building point queries against the `taskAbortedTokens` table.
extension QuerySingleTaskAbortedTokenExt
    on QuerySingle<(Expr<TaskAbortedToken>,)> {
  /// Update the row (if any) in the `taskAbortedTokens` table matching this
  /// [QuerySingle].
  ///
  /// The changes to be applied to the row matching this [QuerySingle] are
  /// defined using the [updateBuilder], which is given an [Expr]
  /// representation of the row being updated and a `set` function to
  /// specify which fields should be updated. The result of the `set`
  /// function should always be returned from the `updateBuilder`.
  ///
  /// Returns an [UpdateSingle] statement on which `.execute()` must be
  /// called for the row to be updated. The resulting statement will
  /// **not** fail, if there are no rows matching this query exists.
  ///
  /// **Example:** decrementing `1` from the `value` field the row with
  /// `id = 1`.
  /// ```dart
  /// await db.mytable
  ///   .byKey(1)
  ///   .update((row, set) => set(
  ///     value: row.value - toExpr(1),
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  UpdateSingle<TaskAbortedToken> update(
    UpdateSet<TaskAbortedToken> Function(
      Expr<TaskAbortedToken> taskAbortedToken,
      UpdateSet<TaskAbortedToken> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> workerToken,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateSingle<TaskAbortedToken>(
    this,
    _$TaskAbortedToken._$table,
    (taskAbortedToken) => updateBuilder(
      taskAbortedToken,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? workerToken,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<TaskAbortedToken>([
        runtimeVersion,
        package,
        workerToken,
        expiresAt,
      ]),
    ),
  );

  /// Delete the row (if any) in the `taskAbortedTokens` table matching this [QuerySingle].
  ///
  /// Returns a [DeleteSingle] statement on which `.execute()` must be called
  /// for the row to be deleted. The resulting statement will **not**
  /// fail, if there are no rows matching this query exists.
  DeleteSingle<TaskAbortedToken> delete() =>
      $ForGeneratedCode.deleteSingle(this, _$TaskAbortedToken._$table);
}

/// Extension methods for expressions on a row in the `taskAbortedTokens` table.
extension ExpressionTaskAbortedTokenExt on Expr<TaskAbortedToken> {
  Expr<String> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String> get workerToken =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime> get expiresAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package].
  Expr<Task> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first
      .asNotNull();
}

extension ExpressionNullableTaskAbortedTokenExt on Expr<TaskAbortedToken?> {
  Expr<String?> get runtimeVersion =>
      $ForGeneratedCode.field(this, 0, $ForGeneratedCode.text);

  Expr<String?> get package =>
      $ForGeneratedCode.field(this, 1, $ForGeneratedCode.text);

  Expr<String?> get workerToken =>
      $ForGeneratedCode.field(this, 2, $ForGeneratedCode.text);

  Expr<DateTime?> get expiresAt =>
      $ForGeneratedCode.field(this, 3, $ForGeneratedCode.dateTime);

  /// Do a subquery lookup of the row from table
  /// `tasks` referenced in
  /// [runtimeVersion], [package].
  ///
  /// The gets the row from table `tasks` where
  /// [Task.runtimeVersion], [Task.package]
  /// is equal to [runtimeVersion], [package], if any.
  ///
  /// If this row is `NULL` the subquery is always return `NULL`.
  Expr<Task?> get task => $ForGeneratedCode
      .subqueryTable(_$Task._$table)
      .where(
        (r) =>
            r.runtimeVersion.equalsUnlessNull(runtimeVersion) &
            r.package.equalsUnlessNull(package),
      )
      .first;

  /// Check if the row is not `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNotNull() =>
      runtimeVersion.isNotNull() &
      package.isNotNull() &
      workerToken.isNotNull();

  /// Check if the row is `NULL`.
  ///
  /// This will check if _primary key_ fields in this row are `NULL`.
  ///
  /// If this is a reference lookup by subquery it might be more efficient
  /// to check if the referencing field is `NULL`.
  Expr<bool> isNull() => isNotNull().not();
}

extension InnerJoinTaskAbortedTokenTaskExt
    on InnerJoin<(Expr<TaskAbortedToken>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskAbortedToken.runtimeVersion] = [Task.runtimeVersion] and [TaskAbortedToken.package] = [Task.package].
  Query<(Expr<TaskAbortedToken>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension LeftJoinTaskAbortedTokenTaskExt
    on LeftJoin<(Expr<TaskAbortedToken>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskAbortedToken.runtimeVersion] = [Task.runtimeVersion] and [TaskAbortedToken.package] = [Task.package].
  Query<(Expr<TaskAbortedToken>, Expr<Task?>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

extension RightJoinTaskAbortedTokenTaskExt
    on RightJoin<(Expr<TaskAbortedToken>,), (Expr<Task>,)> {
  /// Join using the `task` _foreign key_.
  ///
  /// This will match rows where [TaskAbortedToken.runtimeVersion] = [Task.runtimeVersion] and [TaskAbortedToken.package] = [Task.package].
  Query<(Expr<TaskAbortedToken?>, Expr<Task>)> usingTask() => on(
    (a, b) =>
        b.runtimeVersion.equalsUnlessNull(a.runtimeVersion) &
        b.package.equalsUnlessNull(a.package),
  );
}

/// `Table<TaskAbortedToken>` conflict targets for use with `.onConflict`.
enum TaskAbortedTokenConflict {
  /// Conflict with an existing row that has a matching primary key.
  ///
  /// Thus, the other row has matching values for:
  /// `runtimeVersion`, `package`, `workerToken`.
  primaryKey(['runtime_version', 'package', 'worker_token']);

  const TaskAbortedTokenConflict(this._fields);

  final List<String> _fields;
}

extension InsertTaskAbortedTokenExt on Insert<TaskAbortedToken> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskAbortedToken, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflict<TaskAbortedToken> onConflict(
    TaskAbortedTokenConflict target,
  ) => $ForGeneratedCode.insertOnConflict(this, target._fields);
}

extension InsertOnConflictTaskAbortedTokenExt
    on InsertOnConflict<TaskAbortedToken> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskAbortedToken` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  Upsert<TaskAbortedToken> update(
    UpdateSet<TaskAbortedToken> Function(
      Expr<TaskAbortedToken> taskAbortedToken,
      Expr<TaskAbortedToken> excluded,
      UpdateSet<TaskAbortedToken> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> workerToken,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflict<TaskAbortedToken>(
    this,
    (taskAbortedToken, excluded) => updateBuilder(
      taskAbortedToken,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? workerToken,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<TaskAbortedToken>([
        runtimeVersion,
        package,
        workerToken,
        expiresAt,
      ]),
    ),
  );
}

extension InsertSingleTaskAbortedTokenExt on InsertSingle<TaskAbortedToken> {
  /// Build an `INSERT` statement with an `ON CONFLICT` clause.
  ///
  /// The [target] argument specifies the _conflict target_ to be
  /// handled. The _conflict target_ is always a `UNIQUE` constraint or
  /// `PRIMARY KEY` constraint.
  ///
  /// If a row to be inserted violates the _conflict target_ constraint,
  /// then the conflict action is triggered:
  /// * `.doNothing()` to skip insertion of the new row, and,
  /// * `.update((taskAbortedToken, excluded, set) => set(...))` to
  ///   update the conflicting row.
  ///
  /// If a row to be inserted violates a constraint other than the one
  /// specified in _conflict target_ then the entire `INSERT` statement
  /// will fail.
  ///
  /// This is equivalent to `INSERT ... ON CONFLICT (...)` in SQL.
  InsertOnConflictSingle<TaskAbortedToken> onConflict(
    TaskAbortedTokenConflict target,
  ) => $ForGeneratedCode.insertOnConflictSingle(this, target._fields);
}

extension InsertOnConflictSingleTaskAbortedTokenExt
    on InsertOnConflictSingle<TaskAbortedToken> {
  /// Build an `INSERT` statement an [upsert-clause][1].
  ///
  /// When a row to be inserted violates the `UNIQUE` or `PRIMARY KEY`
  /// constraint previously specified as _conflict target_, the existing
  /// row is updated using the expressions defined with the
  /// [updateBuilder]. The [updateBuilder] is given 3 parameters:
  ///   * `taskAbortedToken` an [Expr] representing the existing row in
  ///     the database,
  ///   * `excluded` an [Expr] representing the row to be inserted in the
  ///     database, and,
  ///   * `set` a function to specify which fields should be updated and
  ///     build the [UpdateSet].
  ///
  /// The result of the `set` function should always be immediately
  /// returned from the [updateBuilder].
  ///
  /// **Example:** Insert a counter with `count = 2` or increment the
  /// existing row, if a `PRIMARY KEY` conflict occurs.
  /// ```dart
  /// await db.counters.insertValue(
  ///     name: 'my-counter', // primary key
  ///     count: 2,
  ///   )
  ///   .onConflict(.primaryKey)
  ///   .update((counter, excluded, set) => set(
  ///     count: counter.count + excluded.count,
  ///   ))
  ///   .execute();
  /// ```
  ///
  /// This is equivalent to
  /// `INSERT ... ON CONFLICT (...) UPDATE SET ...` in SQL.
  ///
  /// > [!WARNING]
  /// > The `updateBuilder` callback does not make the update, it builds
  /// > the expressions for updating the rows. You should **never** invoke
  /// > the `set` function more than once, and the result should always
  /// > be returned immediately.
  ///
  /// [1]: https://www.sqlite.org/lang_upsert.html
  UpsertSingle<TaskAbortedToken> update(
    UpdateSet<TaskAbortedToken> Function(
      Expr<TaskAbortedToken> taskAbortedToken,
      Expr<TaskAbortedToken> excluded,
      UpdateSet<TaskAbortedToken> Function({
        Expr<String> runtimeVersion,
        Expr<String> package,
        Expr<String> workerToken,
        Expr<DateTime> expiresAt,
      })
      set,
    )
    updateBuilder,
  ) => $ForGeneratedCode.updateOnConflictSingle<TaskAbortedToken>(
    this,
    (taskAbortedToken, excluded) => updateBuilder(
      taskAbortedToken,
      excluded,
      ({
        Expr<String>? runtimeVersion,
        Expr<String>? package,
        Expr<String>? workerToken,
        Expr<DateTime>? expiresAt,
      }) => $ForGeneratedCode.buildUpdate<TaskAbortedToken>([
        runtimeVersion,
        package,
        workerToken,
        expiresAt,
      ]),
    ),
  );
}

/// Extension methods for building queries projected to a named record.
extension QueryContentNameNamed<A, B>
    on Query<({Expr<A> content, Expr<B> name})> {
  Query<(Expr<A>, Expr<B>)> get _asPositionalQuery =>
      $ForGeneratedCode.renamedRecord(this, (e) => (e.content, e.name));

  static Query<({Expr<A> content, Expr<B> name})> _fromPositionalQuery<A, B>(
    Query<(Expr<A>, Expr<B>)> query,
  ) => $ForGeneratedCode.renamedRecord(
    query,
    (e) => (content: e.$1, name: e.$2),
  );

  static T Function(Expr<A> a, Expr<B> b) _wrapBuilder<T, A, B>(
    T Function(({Expr<A> content, Expr<B> name}) e) builder,
  ) =>
      (a, b) => builder((content: a, name: b));

  /// Query the database for rows in this [Query] as a [Stream].
  Stream<({A content, B name})> stream() async* {
    yield* _asPositionalQuery.stream().map((e) => (content: e.$1, name: e.$2));
  }

  /// Query the database for rows in this [Query] as a [List].
  Future<List<({A content, B name})>> fetch() async => await stream().toList();

  /// Offset [Query] using `OFFSET` clause.
  ///
  /// The resulting [Query] will skip the first [offset] rows.
  Query<({Expr<A> content, Expr<B> name})> offset(int offset) =>
      _fromPositionalQuery(_asPositionalQuery.offset(offset));

  /// Limit [Query] using `LIMIT` clause.
  ///
  /// The resulting [Query] will only return the first [limit] rows.
  Query<({Expr<A> content, Expr<B> name})> limit(int limit) =>
      _fromPositionalQuery(_asPositionalQuery.limit(limit));

  /// Create a projection of this [Query] using `SELECT` clause.
  ///
  /// The [projectionBuilder] **must** return a [Record] where all the
  /// values are [Expr] objects. If something else is returned you will
  /// get a [Query] object which doesn't have any methods!
  ///
  /// All methods and properties on [Query<T>] are extension methods and
  /// they are only defined for records `T` where all the values are
  /// [Expr] objects.
  Query<T> select<T extends Record>(
    T Function(({Expr<A> content, Expr<B> name}) expr) projectionBuilder,
  ) => _asPositionalQuery.select(_wrapBuilder(projectionBuilder));

  /// Filter [Query] using `WHERE` clause.
  ///
  /// Returns a [Query] retaining rows from this [Query] where the expression
  /// returned by [conditionBuilder] evaluates to `true`.
  Query<({Expr<A> content, Expr<B> name})> where(
    Expr<bool?> Function(({Expr<A> content, Expr<B> name}) expr)
    conditionBuilder,
  ) => _fromPositionalQuery(
    _asPositionalQuery.where(_wrapBuilder(conditionBuilder)),
  );
}
