/// 数据库 schema 与迁移。
abstract final class DatabaseSchema {
  static const int version = 1;

  static const String projectsTable = 'projects';
  static const String assetsTable = 'assets';
  static const String metaTable = 'meta';

  static const List<String> createStatements = <String>[
    '''
CREATE TABLE IF NOT EXISTS meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)''',
    '''
CREATE TABLE IF NOT EXISTS projects (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  parent_id INTEGER REFERENCES projects(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  cover_asset_id INTEGER,
  folder_path TEXT,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  is_pinned INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE IF NOT EXISTS assets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  project_id INTEGER REFERENCES projects(id) ON DELETE SET NULL,
  path TEXT NOT NULL UNIQUE,
  original_name TEXT NOT NULL,
  alias TEXT,
  note TEXT,
  tags TEXT NOT NULL DEFAULT '',
  type INTEGER NOT NULL,
  role INTEGER NOT NULL,
  size INTEGER NOT NULL DEFAULT 0,
  modified_at INTEGER NOT NULL,
  added_at INTEGER NOT NULL,
  width INTEGER,
  height INTEGER,
  duration_ms INTEGER,
  thumb_path TEXT,
  is_missing INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER
)''',
    'CREATE INDEX IF NOT EXISTS idx_projects_parent ON projects(parent_id, is_deleted)',
    'CREATE INDEX IF NOT EXISTS idx_projects_favorite ON projects(is_favorite, is_deleted)',
    'CREATE INDEX IF NOT EXISTS idx_assets_project ON assets(project_id, is_deleted)',
    'CREATE INDEX IF NOT EXISTS idx_assets_type_role ON assets(type, role, is_deleted)',
    'CREATE INDEX IF NOT EXISTS idx_assets_added ON assets(added_at)',
    'CREATE INDEX IF NOT EXISTS idx_assets_modified ON assets(modified_at)',
    'CREATE INDEX IF NOT EXISTS idx_assets_missing ON assets(is_missing, is_deleted)',
  ];

  static const String schemaVersionKey = 'schema_version';
}
