-- 医院跳一跳数据库结构
-- 版本：v1.0
-- 创建日期：2026-08-02
-- 数据库方言：MySQL 8.0+
-- 说明：根据 docs/PRD.md 与 admin.html 后台原型整理。

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- 1. 管理员与操作日志
-- ============================================================

CREATE TABLE IF NOT EXISTS admins (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '管理员 ID',
  username VARCHAR(100) NOT NULL COMMENT '管理员用户名',
  password_hash VARCHAR(255) NOT NULL COMMENT '密码 hash，不存明文',
  status VARCHAR(20) NOT NULL DEFAULT 'active' COMMENT 'active/disabled',
  last_login_at DATETIME NULL COMMENT '最近登录时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_admins_username (username),
  KEY idx_admins_status (status),
  CONSTRAINT chk_admins_status CHECK (status IN ('active', 'disabled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员表';

CREATE TABLE IF NOT EXISTS admin_operation_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志 ID',
  admin_id BIGINT UNSIGNED NOT NULL COMMENT '管理员 ID',
  action VARCHAR(100) NOT NULL COMMENT '操作类型',
  target_type VARCHAR(100) NOT NULL COMMENT '操作对象类型',
  target_id VARCHAR(100) NULL COMMENT '操作对象 ID',
  before_value JSON NULL COMMENT '修改前内容',
  after_value JSON NULL COMMENT '修改后内容',
  ip VARCHAR(64) NULL COMMENT 'IP 地址',
  user_agent VARCHAR(500) NULL COMMENT 'User-Agent',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_admin_operation_logs_admin_time (admin_id, created_at),
  KEY idx_admin_operation_logs_target (target_type, target_id),
  CONSTRAINT fk_admin_operation_logs_admin FOREIGN KEY (admin_id) REFERENCES admins(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员操作日志表';

-- ============================================================
-- 2. H5 用户
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户 ID',
  openid VARCHAR(128) NOT NULL COMMENT '微信公众号 openid',
  nickname VARCHAR(100) NULL COMMENT '昵称，可为空',
  avatar_url VARCHAR(500) NULL COMMENT '头像，可为空',
  display_code VARCHAR(32) NOT NULL COMMENT '用户端展示用脱敏标识',
  highest_score INT NOT NULL DEFAULT 0 COMMENT '用户历史最高跳一跳分数',
  highest_score_session_id BIGINT UNSIGNED NULL COMMENT '最高分来源游戏局',
  highest_score_achieved_at DATETIME NULL COMMENT '最高分达成时间',
  play_count INT NOT NULL DEFAULT 0 COMMENT '参与次数',
  risk_level VARCHAR(20) NOT NULL DEFAULT 'none' COMMENT 'none/low/medium/high/critical',
  last_login_at DATETIME NULL COMMENT '最近登录时间',
  last_play_at DATETIME NULL COMMENT '最近参与时间',
  status VARCHAR(20) NOT NULL DEFAULT 'active' COMMENT 'active/disabled',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_users_openid (openid),
  UNIQUE KEY uk_users_display_code (display_code),
  KEY idx_users_leaderboard (highest_score DESC, highest_score_achieved_at ASC, created_at ASC),
  KEY idx_users_status (status),
  KEY idx_users_risk_level (risk_level),
  CONSTRAINT chk_users_status CHECK (status IN ('active', 'disabled')),
  CONSTRAINT chk_users_risk_level CHECK (risk_level IN ('none', 'low', 'medium', 'high', 'critical'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='H5 用户表';

-- ============================================================
-- 3. 题库与 Excel 导入
-- ============================================================

CREATE TABLE IF NOT EXISTS question_import_batches (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '导入批次 ID',
  filename VARCHAR(255) NOT NULL COMMENT '原始文件名',
  total_count INT NOT NULL DEFAULT 0 COMMENT '总行数',
  success_count INT NOT NULL DEFAULT 0 COMMENT '成功数量',
  failed_count INT NOT NULL DEFAULT 0 COMMENT '失败数量',
  error_file_url VARCHAR(500) NULL COMMENT '失败明细文件地址',
  status VARCHAR(20) NOT NULL DEFAULT 'processing' COMMENT 'processing/completed/failed',
  created_by BIGINT UNSIGNED NOT NULL COMMENT '操作管理员',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  completed_at DATETIME NULL COMMENT '完成时间',
  PRIMARY KEY (id),
  KEY idx_question_import_batches_status (status),
  KEY idx_question_import_batches_created_by (created_by),
  CONSTRAINT fk_question_import_batches_admin FOREIGN KEY (created_by) REFERENCES admins(id),
  CONSTRAINT chk_question_import_batches_status CHECK (status IN ('processing', 'completed', 'failed'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题库 Excel 导入批次表';

CREATE TABLE IF NOT EXISTS question_import_errors (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '错误明细 ID',
  batch_id BIGINT UNSIGNED NOT NULL COMMENT '导入批次 ID',
  row_no INT NOT NULL COMMENT 'Excel 行号',
  raw_data JSON NULL COMMENT '原始行数据',
  error_message VARCHAR(1000) NOT NULL COMMENT '失败原因',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_question_import_errors_batch (batch_id),
  CONSTRAINT fk_question_import_errors_batch FOREIGN KEY (batch_id) REFERENCES question_import_batches(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题库 Excel 导入错误明细表';

CREATE TABLE IF NOT EXISTS questions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '题目 ID',
  question TEXT NOT NULL COMMENT '题干',
  option_a TEXT NOT NULL COMMENT '选项 A',
  option_b TEXT NOT NULL COMMENT '选项 B',
  option_c TEXT NOT NULL COMMENT '选项 C',
  option_d TEXT NOT NULL COMMENT '选项 D',
  correct_answer CHAR(1) NOT NULL COMMENT '正确答案：A/B/C/D',
  explanation TEXT NULL COMMENT '解析说明',
  status VARCHAR(20) NOT NULL DEFAULT 'enabled' COMMENT 'enabled/disabled',
  sort_order INT NOT NULL DEFAULT 0 COMMENT '排序值',
  import_batch_id BIGINT UNSIGNED NULL COMMENT '导入批次 ID',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted_at DATETIME NULL COMMENT '软删除时间',
  PRIMARY KEY (id),
  KEY idx_questions_status_deleted (status, deleted_at),
  KEY idx_questions_sort_order (sort_order),
  KEY idx_questions_import_batch (import_batch_id),
  CONSTRAINT fk_questions_import_batch FOREIGN KEY (import_batch_id) REFERENCES question_import_batches(id),
  CONSTRAINT chk_questions_correct_answer CHECK (correct_answer IN ('A', 'B', 'C', 'D')),
  CONSTRAINT chk_questions_status CHECK (status IN ('enabled', 'disabled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题库表';

-- ============================================================
-- 4. 素材资源
-- ============================================================

CREATE TABLE IF NOT EXISTS asset_resources (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '素材 ID',
  asset_key VARCHAR(50) NOT NULL COMMENT '资源位 key：player/boxTop/boxSide/cylTop/cylSide/bg',
  name VARCHAR(100) NOT NULL COMMENT '资源名称',
  description VARCHAR(500) NULL COMMENT '资源说明',
  file_url VARCHAR(500) NULL COMMENT '素材文件地址；bg 留空时使用内置渐变',
  file_type VARCHAR(20) NULL COMMENT 'png/jpg/jpeg/webp',
  file_size BIGINT UNSIGNED NULL COMMENT '文件大小，单位 byte',
  fit_mode VARCHAR(20) NOT NULL DEFAULT 'cover' COMMENT 'cover/contain',
  status VARCHAR(20) NOT NULL DEFAULT 'enabled' COMMENT 'enabled/disabled',
  uploaded_by BIGINT UNSIGNED NULL COMMENT '上传管理员',
  uploaded_at DATETIME NULL COMMENT '上传时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_asset_resources_key (asset_key),
  KEY idx_asset_resources_status (status),
  KEY idx_asset_resources_uploaded_by (uploaded_by),
  CONSTRAINT fk_asset_resources_uploaded_by FOREIGN KEY (uploaded_by) REFERENCES admins(id),
  CONSTRAINT chk_asset_resources_key CHECK (asset_key IN ('player', 'boxTop', 'boxSide', 'cylTop', 'cylSide', 'bg')),
  CONSTRAINT chk_asset_resources_file_type CHECK (file_type IS NULL OR file_type IN ('png', 'jpg', 'jpeg', 'webp')),
  CONSTRAINT chk_asset_resources_fit_mode CHECK (fit_mode IN ('cover', 'contain')),
  CONSTRAINT chk_asset_resources_status CHECK (status IN ('enabled', 'disabled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='游戏素材资源位表';

-- ============================================================
-- 5. 游戏局、游戏事件、答题记录
-- ============================================================

CREATE TABLE IF NOT EXISTS game_sessions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '游戏局 ID',
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户 ID',
  score INT NOT NULL DEFAULT 0 COMMENT '本局跳一跳分数',
  answer_count INT NOT NULL DEFAULT 0 COMMENT '本局答题次数',
  correct_answer_count INT NOT NULL DEFAULT 0 COMMENT '本局答对次数',
  wrong_answer_count INT NOT NULL DEFAULT 0 COMMENT '本局答错次数',
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '开始时间',
  ended_at DATETIME NULL COMMENT '结束时间',
  duration_ms INT NULL COMMENT '本局耗时',
  status VARCHAR(20) NOT NULL DEFAULT 'started' COMMENT 'started/completed/abandoned/suspicious/invalid',
  end_reason VARCHAR(50) NULL COMMENT 'wrong_answer/user_exit/activity_ended/risk/system',
  risk_score INT NOT NULL DEFAULT 0 COMMENT '风险分',
  risk_level VARCHAR(20) NOT NULL DEFAULT 'none' COMMENT 'none/low/medium/high/critical',
  review_status VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT 'pending/approved/rejected',
  client_info JSON NULL COMMENT '客户端信息',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_game_sessions_user_time (user_id, created_at DESC),
  KEY idx_game_sessions_status (status),
  KEY idx_game_sessions_score (score DESC, ended_at ASC),
  KEY idx_game_sessions_risk_level (risk_level),
  KEY idx_game_sessions_review_status (review_status),
  CONSTRAINT fk_game_sessions_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT chk_game_sessions_status CHECK (status IN ('started', 'completed', 'abandoned', 'suspicious', 'invalid')),
  CONSTRAINT chk_game_sessions_end_reason CHECK (end_reason IS NULL OR end_reason IN ('wrong_answer', 'user_exit', 'activity_ended', 'risk', 'system')),
  CONSTRAINT chk_game_sessions_risk_level CHECK (risk_level IN ('none', 'low', 'medium', 'high', 'critical')),
  CONSTRAINT chk_game_sessions_review_status CHECK (review_status IN ('pending', 'approved', 'rejected'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='跳一跳游戏局表';

-- highest_score_session_id 指向 game_sessions.id。
-- 为保持本文件可重复执行，这里不额外添加循环外键约束；业务层应保证来源游戏局存在。

CREATE TABLE IF NOT EXISTS game_events (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '事件 ID',
  session_id BIGINT UNSIGNED NOT NULL COMMENT '游戏局 ID',
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户 ID',
  event_type VARCHAR(50) NOT NULL COMMENT 'start/jump_success/jump_failed/question_shown/answer_submitted/score_sync/complete',
  sequence_no INT NOT NULL COMMENT '客户端事件序号',
  score INT NULL COMMENT '事件发生时分数',
  client_timestamp DATETIME NULL COMMENT '客户端时间',
  server_received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '服务端接收时间',
  payload JSON NULL COMMENT '事件详情',
  signature_valid BOOLEAN NULL COMMENT '签名是否有效',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_game_events_session_sequence (session_id, sequence_no),
  KEY idx_game_events_user_time (user_id, created_at DESC),
  KEY idx_game_events_event_type (event_type),
  CONSTRAINT fk_game_events_session FOREIGN KEY (session_id) REFERENCES game_sessions(id),
  CONSTRAINT fk_game_events_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT chk_game_events_type CHECK (event_type IN ('start', 'jump_success', 'jump_failed', 'question_shown', 'answer_submitted', 'score_sync', 'complete'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='游戏关键事件表';

CREATE TABLE IF NOT EXISTS answer_records (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '答题记录 ID',
  session_id BIGINT UNSIGNED NOT NULL COMMENT '游戏局 ID',
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户 ID',
  question_id BIGINT UNSIGNED NOT NULL COMMENT '题目 ID',
  selected_answer CHAR(1) NOT NULL COMMENT '用户选择：A/B/C/D',
  correct_answer CHAR(1) NOT NULL COMMENT '当时正确答案快照',
  is_correct BOOLEAN NOT NULL COMMENT '是否正确',
  score_before INT NULL COMMENT '答题触发时的游戏分数',
  score_after INT NULL COMMENT '答题完成后的游戏分数',
  question_snapshot JSON NULL COMMENT '题目与选项快照',
  answered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '答题时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_answer_records_session_time (session_id, created_at ASC),
  KEY idx_answer_records_user_time (user_id, created_at DESC),
  KEY idx_answer_records_question (question_id),
  KEY idx_answer_records_is_correct (is_correct),
  CONSTRAINT fk_answer_records_session FOREIGN KEY (session_id) REFERENCES game_sessions(id),
  CONSTRAINT fk_answer_records_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_answer_records_question FOREIGN KEY (question_id) REFERENCES questions(id),
  CONSTRAINT chk_answer_records_selected CHECK (selected_answer IN ('A', 'B', 'C', 'D')),
  CONSTRAINT chk_answer_records_correct CHECK (correct_answer IN ('A', 'B', 'C', 'D'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='跳跃失败后答题记录表';

-- ============================================================
-- 6. 富文本内容与系统设置
-- ============================================================

CREATE TABLE IF NOT EXISTS content_pages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '内容 ID',
  type VARCHAR(50) NOT NULL COMMENT 'activity_rule/privacy_policy',
  title VARCHAR(200) NOT NULL COMMENT '标题',
  content_html MEDIUMTEXT NOT NULL COMMENT '已过滤 HTML',
  content_json JSON NULL COMMENT '编辑器原始结构',
  status VARCHAR(20) NOT NULL DEFAULT 'draft' COMMENT 'draft/published/archived',
  version INT NOT NULL DEFAULT 1 COMMENT '版本号',
  created_by BIGINT UNSIGNED NOT NULL COMMENT '创建管理员',
  published_by BIGINT UNSIGNED NULL COMMENT '发布管理员',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  published_at DATETIME NULL COMMENT '发布时间',
  PRIMARY KEY (id),
  KEY idx_content_pages_type_status_version (type, status, version DESC),
  KEY idx_content_pages_created_by (created_by),
  KEY idx_content_pages_published_by (published_by),
  CONSTRAINT fk_content_pages_created_by FOREIGN KEY (created_by) REFERENCES admins(id),
  CONSTRAINT fk_content_pages_published_by FOREIGN KEY (published_by) REFERENCES admins(id),
  CONSTRAINT chk_content_pages_type CHECK (type IN ('activity_rule', 'privacy_policy')),
  CONSTRAINT chk_content_pages_status CHECK (status IN ('draft', 'published', 'archived'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='富文本内容页表';

CREATE TABLE IF NOT EXISTS system_settings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '设置 ID，单活动阶段通常只有一行',
  activity_title VARCHAR(200) NOT NULL COMMENT '活动标题',
  start_time DATETIME NOT NULL COMMENT '活动开始时间',
  end_time DATETIME NOT NULL COMMENT '活动结束时间',
  leaderboard_limit INT NOT NULL DEFAULT 100 COMMENT '用户端排行榜展示数量',
  show_realtime_leaderboard BOOLEAN NOT NULL DEFAULT TRUE COMMENT '是否展示实时榜单',
  show_frozen_leaderboard BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否展示冻结榜单',
  anti_cheat_enabled BOOLEAN NOT NULL DEFAULT TRUE COMMENT '是否启用防作弊',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  CONSTRAINT chk_system_settings_time CHECK (start_time < end_time),
  CONSTRAINT chk_system_settings_leaderboard_limit CHECK (leaderboard_limit > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统设置表';

-- ============================================================
-- 7. 防作弊
-- ============================================================

CREATE TABLE IF NOT EXISTS anti_cheat_events (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '风险事件 ID',
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户 ID',
  session_id BIGINT UNSIGNED NULL COMMENT '游戏局 ID',
  event_id BIGINT UNSIGNED NULL COMMENT '游戏事件 ID',
  rule_code VARCHAR(100) NOT NULL COMMENT '风控规则编码',
  risk_level VARCHAR(20) NOT NULL COMMENT 'low/medium/high/critical',
  risk_score INT NOT NULL COMMENT '风险分',
  evidence JSON NULL COMMENT '命中证据',
  status VARCHAR(20) NOT NULL DEFAULT 'open' COMMENT 'open/confirmed/ignored/resolved',
  reviewed_by BIGINT UNSIGNED NULL COMMENT '审核管理员',
  reviewed_at DATETIME NULL COMMENT '审核时间',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  KEY idx_anti_cheat_events_user_time (user_id, created_at DESC),
  KEY idx_anti_cheat_events_session (session_id),
  KEY idx_anti_cheat_events_risk_status (risk_level, status),
  KEY idx_anti_cheat_events_rule_code (rule_code),
  CONSTRAINT fk_anti_cheat_events_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_anti_cheat_events_session FOREIGN KEY (session_id) REFERENCES game_sessions(id),
  CONSTRAINT fk_anti_cheat_events_event FOREIGN KEY (event_id) REFERENCES game_events(id),
  CONSTRAINT fk_anti_cheat_events_reviewed_by FOREIGN KEY (reviewed_by) REFERENCES admins(id),
  CONSTRAINT chk_anti_cheat_events_risk_level CHECK (risk_level IN ('low', 'medium', 'high', 'critical')),
  CONSTRAINT chk_anti_cheat_events_status CHECK (status IN ('open', 'confirmed', 'ignored', 'resolved'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='防作弊风险事件表';

CREATE TABLE IF NOT EXISTS anti_cheat_rules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '规则 ID',
  rule_code VARCHAR(100) NOT NULL COMMENT '规则编码',
  name VARCHAR(100) NOT NULL COMMENT '规则名称',
  description VARCHAR(500) NULL COMMENT '规则说明',
  threshold_value VARCHAR(100) NULL COMMENT '阈值配置，原型中包括分数、时长、请求频率等',
  enabled BOOLEAN NOT NULL DEFAULT TRUE COMMENT '是否启用',
  auto_exclude BOOLEAN NOT NULL DEFAULT FALSE COMMENT '命中后是否自动排除',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_anti_cheat_rules_code (rule_code),
  KEY idx_anti_cheat_rules_enabled (enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='防作弊规则配置表';

-- ============================================================
-- 8. 排行榜冻结
-- ============================================================

CREATE TABLE IF NOT EXISTS leaderboard_freezes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '冻结批次 ID',
  name VARCHAR(200) NOT NULL COMMENT '冻结名称',
  status VARCHAR(20) NOT NULL DEFAULT 'draft' COMMENT 'draft/frozen/cancelled',
  total_count INT NOT NULL DEFAULT 0 COMMENT '榜单人数',
  generated_by BIGINT UNSIGNED NOT NULL COMMENT '生成人',
  frozen_by BIGINT UNSIGNED NULL COMMENT '冻结人',
  generated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  frozen_at DATETIME NULL COMMENT '冻结时间',
  remark TEXT NULL COMMENT '备注',
  PRIMARY KEY (id),
  KEY idx_leaderboard_freezes_status (status),
  KEY idx_leaderboard_freezes_generated_by (generated_by),
  KEY idx_leaderboard_freezes_frozen_by (frozen_by),
  CONSTRAINT fk_leaderboard_freezes_generated_by FOREIGN KEY (generated_by) REFERENCES admins(id),
  CONSTRAINT fk_leaderboard_freezes_frozen_by FOREIGN KEY (frozen_by) REFERENCES admins(id),
  CONSTRAINT chk_leaderboard_freezes_status CHECK (status IN ('draft', 'frozen', 'cancelled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='排行榜冻结批次表';

CREATE TABLE IF NOT EXISTS leaderboard_freeze_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '冻结明细 ID',
  freeze_id BIGINT UNSIGNED NOT NULL COMMENT '冻结批次 ID',
  rank_no INT NOT NULL COMMENT '名次',
  user_id BIGINT UNSIGNED NOT NULL COMMENT '用户 ID',
  display_code VARCHAR(32) NOT NULL COMMENT '用户端展示码快照',
  score INT NOT NULL COMMENT '冻结分数',
  achieved_at DATETIME NULL COMMENT '达成时间',
  session_id BIGINT UNSIGNED NULL COMMENT '最高分来源游戏局',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_leaderboard_freeze_items_rank (freeze_id, rank_no),
  KEY idx_leaderboard_freeze_items_user (freeze_id, user_id),
  KEY idx_leaderboard_freeze_items_session (session_id),
  CONSTRAINT fk_leaderboard_freeze_items_freeze FOREIGN KEY (freeze_id) REFERENCES leaderboard_freezes(id),
  CONSTRAINT fk_leaderboard_freeze_items_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_leaderboard_freeze_items_session FOREIGN KEY (session_id) REFERENCES game_sessions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='排行榜冻结明细表';

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 9. 初始化数据
-- ============================================================

INSERT INTO admins (id, username, password_hash, status)
VALUES (1, 'admin', '$2y$10$replace_with_real_password_hash', 'active')
ON DUPLICATE KEY UPDATE username = VALUES(username);

INSERT INTO system_settings (
  id,
  activity_title,
  start_time,
  end_time,
  leaderboard_limit,
  show_realtime_leaderboard,
  show_frozen_leaderboard,
  anti_cheat_enabled
)
VALUES (
  1,
  '医院跳一跳',
  '2026-08-01 00:00:00',
  '2026-08-31 23:59:59',
  100,
  TRUE,
  FALSE,
  TRUE
)
ON DUPLICATE KEY UPDATE
  activity_title = VALUES(activity_title),
  start_time = VALUES(start_time),
  end_time = VALUES(end_time),
  leaderboard_limit = VALUES(leaderboard_limit),
  show_realtime_leaderboard = VALUES(show_realtime_leaderboard),
  show_frozen_leaderboard = VALUES(show_frozen_leaderboard),
  anti_cheat_enabled = VALUES(anti_cheat_enabled);

INSERT INTO asset_resources (
  asset_key,
  name,
  description,
  file_url,
  file_type,
  fit_mode,
  status,
  uploaded_by,
  uploaded_at
)
VALUES
  ('player', '小人（护士）', '透明底 PNG，建议宽高比约 1:2，图片底部为脚。', 'assets/player.png', 'png', 'contain', 'enabled', 1, NOW()),
  ('boxTop', '方块平台顶面（药箱盖）', '用于方块平台顶面贴图。', 'assets/box-top.png', 'png', 'cover', 'enabled', 1, NOW()),
  ('boxSide', '方块平台侧面（药箱身）', '用于方块平台侧面贴图。', 'assets/box-side.png', 'png', 'cover', 'enabled', 1, NOW()),
  ('cylTop', '圆柱平台顶面（药罐盖）', '用于圆柱平台顶面贴图。', 'assets/cylinder-top.jpg', 'jpg', 'cover', 'enabled', 1, NOW()),
  ('cylSide', '圆柱平台侧面（药瓶身）', '用于圆柱平台侧面贴图。', 'assets/cylinder-side.jpg', 'jpg', 'cover', 'enabled', 1, NOW()),
  ('bg', '整页底图（医院主题）', '整页背景图；file_url 留空时使用内置渐变背景。', 'assets/bg.jpg', 'jpg', 'cover', 'enabled', 1, NOW())
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  file_url = VALUES(file_url),
  file_type = VALUES(file_type),
  fit_mode = VALUES(fit_mode),
  status = VALUES(status),
  uploaded_by = VALUES(uploaded_by),
  uploaded_at = VALUES(uploaded_at);

INSERT INTO anti_cheat_rules (rule_code, name, description, threshold_value, enabled, auto_exclude)
VALUES
  ('SCORE_SPEED_HIGH', '分数增长速度异常', '单位时间内分数增长超过正常范围。', '160', TRUE, TRUE),
  ('TIME_VARIANCE_LOW', '跳跃间隔过于稳定', '跳跃事件间隔低波动，疑似脚本。', '60', TRUE, FALSE),
  ('API_RATE_LIMIT', '接口请求频率异常', '短时间内请求次数超过阈值。', '120/min', TRUE, TRUE),
  ('SIGNATURE_INVALID', '客户端签名异常', '游戏事件签名缺失或校验失败。', 'enabled', TRUE, TRUE)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  threshold_value = VALUES(threshold_value),
  enabled = VALUES(enabled),
  auto_exclude = VALUES(auto_exclude);
