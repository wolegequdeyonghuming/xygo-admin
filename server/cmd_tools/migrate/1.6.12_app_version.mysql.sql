-- APP 版本管理表
CREATE TABLE IF NOT EXISTS xy_app_version (
  id BIGINT NOT NULL,
  version_name VARCHAR(50) NOT NULL COMMENT '版本名，如 1.0.1',
  version_code INT NOT NULL COMMENT '版本号，自增比较用',
  file_path VARCHAR(255) NOT NULL COMMENT 'APK 文件地址',
  file_size BIGINT NOT NULL DEFAULT 0 COMMENT '文件大小字节',
  changelog TEXT COMMENT '更新说明',
  force_update TINYINT NOT NULL DEFAULT 0 COMMENT '是否强制更新',
  is_current TINYINT NOT NULL DEFAULT 0 COMMENT '是否当前版本',
  created_by BIGINT NOT NULL DEFAULT 0,
  created_at INT NOT NULL,
  updated_at INT NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='APP 版本管理';
