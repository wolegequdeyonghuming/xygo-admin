-- 订单模块重构：新表、字典、角色、菜单与权限种子（PostgreSQL）

CREATE TABLE IF NOT EXISTS xy_order (
  id bigint NOT NULL,
  order_no varchar(24) NOT NULL,
  order_status smallint NOT NULL DEFAULT 10,
  telemarketer_id bigint NOT NULL DEFAULT 0,
  dispatcher_id bigint,
  agent_id bigint,
  handler_id bigint DEFAULT 0,
  schedule_date timestamp,
  customer_name varchar(20) NOT NULL,
  available_time_desc varchar(255),
  area integer,
  install_address varchar(255),
  contact_phone varchar(50) NOT NULL,
  business_type varchar(100),
  expiry_date varchar(50),
  primary_tel_no varchar(50),
  appoint_result smallint,
  appoint_time timestamp,
  appoint_desc varchar(255),
  visit_result smallint,
  visit_date timestamp,
  visit_fail_reason varchar(255),
  dealt_business_type varchar(100),
  porting_status varchar(255),
  customer_real_name varchar(20),
  customer_id_number varchar(50),
  paid_amount numeric(10,2),
  is_rural_order smallint DEFAULT 0,
  new_phone_no varchar(50),
  device_serial varchar(50),
  broadband_account varchar(50),
  is_completed smallint DEFAULT 0,
  subsidy_amount numeric(10,2),
  agency_no varchar(10),
  is_new varchar(10),
  attachment_id text,
  archive_reason varchar(255),
  archive_remark text,
  last_action_at bigint,
  last_action_by bigint,
  created_by bigint,
  created_at bigint,
  updated_at bigint,
  is_deleted smallint DEFAULT 0,
  remark text,
  PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uk_order_no ON xy_order (order_no);
CREATE INDEX IF NOT EXISTS idx_status_agent ON xy_order (order_status, agent_id);
CREATE INDEX IF NOT EXISTS idx_status_tele ON xy_order (order_status, telemarketer_id);
CREATE INDEX IF NOT EXISTS idx_schedule_date ON xy_order (schedule_date);
CREATE INDEX IF NOT EXISTS idx_visit_date ON xy_order (visit_date);
CREATE INDEX IF NOT EXISTS idx_created_at ON xy_order (created_at);

CREATE TABLE IF NOT EXISTS xy_order_flow (
  id bigint NOT NULL,
  order_id bigint NOT NULL,
  action varchar(32) NOT NULL,
  from_status smallint NOT NULL,
  to_status smallint NOT NULL,
  operator_id bigint NOT NULL,
  operator_role varchar(64),
  operator_name varchar(50),
  owner_id bigint,
  target_user_id bigint,
  remark varchar(500),
  payload text,
  created_at bigint NOT NULL,
  PRIMARY KEY (id)
);
CREATE INDEX IF NOT EXISTS idx_flow_order ON xy_order_flow (order_id, id);
CREATE INDEX IF NOT EXISTS idx_flow_action ON xy_order_flow (action);
CREATE INDEX IF NOT EXISTS idx_flow_operator ON xy_order_flow (operator_id, created_at);
CREATE INDEX IF NOT EXISTS idx_flow_target ON xy_order_flow (target_user_id);

CREATE TABLE IF NOT EXISTS xy_order_comment (
  id bigint NOT NULL,
  order_id bigint NOT NULL,
  step varchar(16),
  user_id bigint NOT NULL,
  content text NOT NULL,
  is_deleted smallint DEFAULT 0,
  created_at bigint,
  updated_at bigint,
  PRIMARY KEY (id)
);
CREATE INDEX IF NOT EXISTS idx_comment_order ON xy_order_comment (order_id, created_at);
CREATE INDEX IF NOT EXISTS idx_comment_user ON xy_order_comment (user_id);

CREATE TABLE IF NOT EXISTS xy_order_perm (
  id bigint NOT NULL,
  role_key varchar(64) NOT NULL,
  perm_key varchar(16) NOT NULL,
  can_operate smallint NOT NULL DEFAULT 0,
  updated_by bigint,
  updated_at bigint,
  PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uk_role_perm ON xy_order_perm (role_key, perm_key);

CREATE TABLE IF NOT EXISTS xy_order_scope (
  id bigint NOT NULL,
  role_key varchar(64) NOT NULL,
  scope_type varchar(16) NOT NULL,
  status_filter varchar(64),
  updated_by bigint,
  updated_at bigint,
  PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uk_role ON xy_order_scope (role_key);

CREATE TABLE IF NOT EXISTS xy_order_export_template (
  id bigint NOT NULL,
  name varchar(100) NOT NULL,
  attachment_id bigint NOT NULL,
  column_map text,
  is_enabled smallint NOT NULL DEFAULT 0,
  remark varchar(255),
  created_by bigint,
  created_at bigint,
  updated_by bigint,
  updated_at bigint,
  is_deleted smallint DEFAULT 0,
  PRIMARY KEY (id)
);
CREATE INDEX IF NOT EXISTS idx_template_enabled ON xy_order_export_template (is_enabled);

CREATE TABLE IF NOT EXISTS xy_order_notify_rule (
  id bigint NOT NULL,
  action varchar(32) NOT NULL,
  enabled smallint NOT NULL DEFAULT 1,
  receiver_json text,
  title_template varchar(255),
  content_template varchar(500),
  remark varchar(255),
  updated_by bigint,
  updated_at bigint,
  PRIMARY KEY (id)
);
CREATE UNIQUE INDEX IF NOT EXISTS uk_notify_action ON xy_order_notify_rule (action);

ALTER TABLE xy_admin_notice ADD COLUMN IF NOT EXISTS biz_type varchar(32);
ALTER TABLE xy_admin_notice ADD COLUMN IF NOT EXISTS biz_id bigint;
ALTER TABLE xy_admin_notice ADD COLUMN IF NOT EXISTS link varchar(255);

UPDATE xy_sys_dict_data SET value = '10', label = '待派单', sort = 0 WHERE id = 17;
UPDATE xy_sys_dict_data SET value = '20', label = '待预约', sort = 1 WHERE id = 18;
UPDATE xy_sys_dict_data SET value = '30', label = '待上门', sort = 2 WHERE id = 19;
UPDATE xy_sys_dict_data SET value = '40', label = '待话务处理', sort = 3 WHERE id = 20;
UPDATE xy_sys_dict_data SET value = '50', label = '待跟进', sort = 4 WHERE id = 21;
UPDATE xy_sys_dict_data SET value = '90', label = '已完成', sort = 5 WHERE id = 22;
UPDATE xy_sys_dict_data SET value = '60', label = '未成交', sort = 6 WHERE id = 23;

INSERT INTO xy_admin_role (id, name, "key", data_scope, custom_depts, pid, level, tree, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (12, '派单员', 'dispatcher', 1, '[]', 0, 1, '0', 5, 1, '负责订单派单与改派', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);

UPDATE xy_admin_user_role SET role_id = 12 WHERE role_id = 8;
UPDATE xy_admin_user_role SET role_id = 6 WHERE role_id = 9;
DELETE FROM xy_admin_role_menu WHERE role_id IN (8, 9);
DELETE FROM xy_admin_role WHERE id IN (8, 9);

DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT id FROM xy_admin_menu WHERE path LIKE '%biz-order%' OR component LIKE '%biz-order%');
DELETE FROM xy_admin_menu WHERE path LIKE '%biz-order%' OR component LIKE '%biz-order%';

INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9001, 0, 1, '订单管理', 'OrderDir', '/order', '', '', 'mdi:clipboard-text-outline', 0, 0, '', '', '', 0, 0, 0, '', '', 0, 0, 2, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9002, 9001, 2, '订单列表', 'OrderManage', 'order/manage/index', '/order/manage/index', '', '', 0, 0, '', '', '["GET /admin/order/list","GET /admin/order/view"]', 0, 0, 0, '', '/order', 0, 0, 1, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9003, 9001, 2, '待跟进', 'OrderFollow', 'order/follow', '/order/manage/follow/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 2, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9004, 9001, 2, '未成交', 'OrderClosed', 'order/closed', '/order/manage/closed/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 3, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9005, 9001, 2, '已完成', 'OrderCompleted', 'order/completed', '/order/manage/completed/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 4, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9006, 9001, 1, '订单配置', 'OrderConfigDir', '/order/config', '', '', '', 0, 0, '', '', '', 0, 0, 0, '', '', 0, 0, 5, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9007, 9006, 2, '权限配置', 'OrderPermConfig', 'order/config/perm', '/order/config/perm/index', '', '', 0, 0, '', '', '["GET /admin/order/config","POST /admin/order/config/scope/save","POST /admin/order/config/perm/save"]', 0, 0, 0, '', '/order', 0, 0, 1, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9008, 9006, 2, '导出模板', 'OrderTemplateConfig', 'order/config/template', '/order/config/template/index', '', '', 0, 0, '', '', '["GET /admin/order/template/list","POST /admin/order/template/upload","POST /admin/order/template/enable","POST /admin/order/template/delete","GET /admin/order/template/download"]', 0, 0, 0, '', '/order', 0, 0, 2, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9009, 9006, 2, '通知规则', 'OrderNotifyConfig', 'order/config/notify', '/order/config/notify/index', '', '', 0, 0, '', '', '["GET /admin/order/notify/rule/list","POST /admin/order/notify/rule/save"]', 0, 0, 0, '', '/order', 0, 0, 3, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9101, 9002, 3, '录单', 'OrderRecord', '', '', '', '', 0, 0, '', '', '["POST /admin/order/record/save"]', 0, 0, 0, '', '', 0, 0, 1, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9102, 9002, 3, '派单', 'OrderDispatch', '', '', '', '', 0, 0, '', '', '["POST /admin/order/dispatch","POST /admin/order/reassign","GET /admin/order/dispatch/board","GET /admin/order/agents"]', 0, 0, 0, '', '', 0, 0, 2, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9103, 9002, 3, '预约', 'OrderAppoint', '', '', '', '', 0, 0, '', '', '["POST /admin/order/appoint"]', 0, 0, 0, '', '', 0, 0, 3, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9104, 9002, 3, '上门', 'OrderVisit', '', '', '', '', 0, 0, '', '', '["POST /admin/order/visit"]', 0, 0, 0, '', '', 0, 0, 4, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9105, 9002, 3, '话务处理', 'OrderHandle', '', '', '', '', 0, 0, '', '', '["POST /admin/order/handle"]', 0, 0, 0, '', '', 0, 0, 5, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9106, 9002, 3, '激活', 'OrderReopen', '', '', '', '', 0, 0, '', '', '["POST /admin/order/reopen","POST /admin/order/archive/change"]', 0, 0, 0, '', '', 0, 0, 6, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9107, 9002, 3, '删除', 'OrderDelete', '', '', '', '', 0, 0, '', '', '["POST /admin/order/delete"]', 0, 0, 0, '', '', 0, 0, 7, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9108, 9002, 3, '导出', 'OrderExport', '', '', '', '', 0, 0, '', '', '["GET /admin/order/export"]', 0, 0, 0, '', '', 0, 0, 8, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9109, 9002, 3, '修改', 'OrderAdminEdit', '', '', '', '', 0, 0, '', '', '["POST /admin/order/admin/save"]', 0, 0, 0, '', '', 0, 0, 9, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::bigint, EXTRACT(EPOCH FROM NOW())::bigint);

INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 1, id FROM xy_admin_menu WHERE id BETWEEN 9001 AND 9009 OR id BETWEEN 9101 AND 9109;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 6, id FROM xy_admin_menu WHERE id BETWEEN 9001 AND 9009 OR id BETWEEN 9101 AND 9109;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 7, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9101, 9105, 9106, 9108);
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 11, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9103, 9104);
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 12, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9102, 9108);

INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES
(1, 'telemarketer', 'own_record', NULL, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(2, 'dispatcher', 'all', NULL, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(3, 'agent', 'own_agent', '20,30,90', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(4, 'admin', 'all', NULL, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(5, 'super_admin', 'all', NULL, 0, EXTRACT(EPOCH FROM NOW())::bigint);

INSERT INTO xy_order_perm (id, role_key, perm_key, can_operate, updated_by, updated_at) VALUES
(101, 'telemarketer', 'record', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(102, 'dispatcher', 'dispatch', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(103, 'agent', 'appoint', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(104, 'agent', 'visit', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(105, 'telemarketer', 'handle', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(106, 'telemarketer', 'reopen', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(107, 'telemarketer', 'archiveChange', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(108, 'telemarketer', 'delete', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(109, 'dispatcher', 'export', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(110, 'telemarketer', 'commentAdd', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(111, 'dispatcher', 'commentAdd', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(112, 'agent', 'commentAdd', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint),
(113, 'admin', 'adminEdit', 1, 0, EXTRACT(EPOCH FROM NOW())::bigint);

INSERT INTO xy_order_notify_rule (id, action, enabled, receiver_json, title_template, content_template, remark, updated_by, updated_at) VALUES
(1, 'record.create', 1, '[{"type":"role","value":"dispatcher"}]', '新订单待派单', '订单 {orderNo}（{customerName}）已录单，等待派单', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(2, 'dispatch', 1, '[{"type":"agent"}]', '新订单待预约', '订单 {orderNo}（{customerName}）已派给你，请及时预约', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(3, 'reassign', 1, '[{"type":"agent"}]', '订单已改派给你', '订单 {orderNo}（{customerName}）已改派给你', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(4, 'appoint', 1, '[{"type":"creator"}]', '预约结果：{statusName}', '订单 {orderNo}（{customerName}）预约结果：{statusName}', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(5, 'visit', 1, '[{"type":"creator"}]', '上门结果：{statusName}', '订单 {orderNo}（{customerName}）上门结果：{statusName}', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(6, 'handle.reschedule', 1, '[{"type":"role","value":"dispatcher"}]', '二次排单待派单', '订单 {orderNo}（{customerName}）二次排单，等待重新派单', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(7, 'reopen', 1, '[{"type":"role","value":"dispatcher"}]', '订单已激活', '订单 {orderNo}（{customerName}）已激活，等待派单', '', 0, EXTRACT(EPOCH FROM NOW())::bigint),
(8, 'admin.edit', 0, '[{"type":"handler"}]', '订单被修改', '订单 {orderNo} 被 {operator} 修改', '', 0, EXTRACT(EPOCH FROM NOW())::bigint);
