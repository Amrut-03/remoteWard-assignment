/// Table/column names and versioned migrations live in one place so the
/// service layer never hand-types a column name.
abstract final class Tables {
  static const owners = 'owners';
  static const feedback = 'feedback';
  static const media = 'feedback_media';
}

abstract final class Schema {
  static const version = 1;

  /// Index `n` holds the statements that move the schema from version `n` to `n + 1`.
  /// A fresh install runs them all; an upgrade runs only the missing tail.
  /// To change the schema, append a step and bump [version]. Never edit a shipped step.
  static const List<List<String>> migrations = [
    // v0 -> v1
    [
      '''
      CREATE TABLE ${Tables.owners} (
        uid            TEXT PRIMARY KEY,
        email          TEXT NOT NULL,
        display_name   TEXT,
        photo_url      TEXT,
        first_seen_at  INTEGER NOT NULL,
        last_seen_at   INTEGER NOT NULL
      )
      ''',
      '''
      CREATE TABLE ${Tables.feedback} (
        id              TEXT PRIMARY KEY,
        reference       TEXT NOT NULL UNIQUE,
        owner_uid       TEXT NOT NULL REFERENCES ${Tables.owners}(uid),
        reporter_name   TEXT NOT NULL,
        reporter_email  TEXT NOT NULL,
        reporter_phone  TEXT NOT NULL,
        title           TEXT NOT NULL,
        category        TEXT NOT NULL,
        severity        TEXT NOT NULL,
        description     TEXT NOT NULL,
        device_summary  TEXT NOT NULL,
        created_at      INTEGER NOT NULL
      )
      ''',
      'CREATE INDEX idx_feedback_owner_created ON ${Tables.feedback}(owner_uid, created_at DESC)',
      '''
      CREATE TABLE ${Tables.media} (
        id             TEXT PRIMARY KEY,
        feedback_id    TEXT NOT NULL REFERENCES ${Tables.feedback}(id) ON DELETE CASCADE,
        kind           TEXT NOT NULL,
        uri            TEXT NOT NULL,
        relative_path  TEXT NOT NULL,
        display_name   TEXT NOT NULL,
        mime_type      TEXT NOT NULL,
        size_bytes     INTEGER NOT NULL,
        position       INTEGER NOT NULL
      )
      ''',
      'CREATE INDEX idx_media_feedback ON ${Tables.media}(feedback_id, position)',
    ],
  ];
}
