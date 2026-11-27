CREATE TABLE IF NOT EXISTS xy_app_version (
  id BIGINT NOT NULL,
  version_name VARCHAR(50) NOT NULL,
  version_code INT NOT NULL,
  file_path VARCHAR(255) NOT NULL,
  file_size BIGINT NOT NULL DEFAULT 0,
  changelog TEXT,
  force_update SMALLINT NOT NULL DEFAULT 0,
  is_current SMALLINT NOT NULL DEFAULT 0,
  created_by BIGINT NOT NULL DEFAULT 0,
  created_at INT NOT NULL,
  updated_at INT NOT NULL,
  PRIMARY KEY (id)
);
