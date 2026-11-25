-- 订单模块重构：新表、字典、角色、菜单与权限种子（MySQL）
-- 旧表 xy_biz_order 与 xy_biz_order_details 的清理放在后续版本，先建新表

CREATE TABLE IF NOT EXISTS xy_order (
  id bigint NOT NULL COMMENT '主键（时间戳）',
  order_no varchar(24) NOT NULL COMMENT '订单编号',
  order_status tinyint NOT NULL DEFAULT 10 COMMENT '10待派单 20待预约 30待上门 40待话务处理 50待跟进 60未成交 90已完成',
  telemarketer_id bigint NOT NULL DEFAULT 0 COMMENT '录单话务员',
  dispatcher_id bigint DEFAULT NULL COMMENT '最近派单员',
  agent_id bigint DEFAULT NULL COMMENT '当前收单员，回 10 时清空',
  handler_id bigint DEFAULT 0 COMMENT '当前责任人，0为角色池（派单员）',
  schedule_date datetime DEFAULT NULL COMMENT '排单日期',
  customer_name varchar(20) NOT NULL COMMENT '客户姓名',
  available_time_desc varchar(255) DEFAULT NULL COMMENT '可联系时间',
  area int DEFAULT NULL COMMENT '区县（字典 area）',
  install_address varchar(255) DEFAULT NULL COMMENT '安装地址',
  contact_phone varchar(50) NOT NULL COMMENT '联系电话',
  business_type varchar(100) DEFAULT NULL COMMENT '预约业务',
  expiry_date varchar(50) DEFAULT NULL COMMENT '到期时间',
  primary_tel_no varchar(50) DEFAULT NULL COMMENT '主卡号码',
  appoint_result tinyint DEFAULT NULL COMMENT '预约结果 1成功 2失败',
  appoint_time datetime DEFAULT NULL COMMENT '预约上门时间',
  appoint_desc varchar(255) DEFAULT NULL COMMENT '预约情况',
  visit_result tinyint DEFAULT NULL COMMENT '上门结果 1成交 2未成交',
  visit_date datetime DEFAULT NULL COMMENT '上门日期',
  visit_fail_reason varchar(255) DEFAULT NULL COMMENT '上门未成交原因',
  dealt_business_type varchar(100) DEFAULT NULL COMMENT '成交业务',
  porting_status varchar(255) DEFAULT NULL COMMENT '携转情况',
  customer_real_name varchar(20) DEFAULT NULL COMMENT '客户实际姓名',
  customer_id_number varchar(50) DEFAULT NULL COMMENT '客户身份证号',
  paid_amount decimal(10,2) DEFAULT NULL COMMENT '实缴额度（元）',
  is_rural_order tinyint DEFAULT 0 COMMENT '是否乡下单',
  new_phone_no varchar(50) DEFAULT NULL COMMENT '新开号码',
  device_serial varchar(50) DEFAULT NULL COMMENT '终端串码',
  broadband_account varchar(50) DEFAULT NULL COMMENT '宽带账号',
  is_completed tinyint DEFAULT 0 COMMENT '是否完工',
  subsidy_amount decimal(10,2) DEFAULT NULL COMMENT '话补',
  agency_no varchar(10) DEFAULT NULL COMMENT '工号',
  is_new varchar(10) DEFAULT NULL COMMENT '是否纯新增',
  attachment_id text COMMENT '附件ID（逗号分隔）',
  archive_reason varchar(255) DEFAULT NULL COMMENT '未成交或待跟进原因',
  archive_remark text COMMENT '处理备注',
  last_action_at bigint DEFAULT NULL COMMENT '最后操作时间',
  last_action_by bigint DEFAULT NULL COMMENT '最后操作人',
  created_by bigint DEFAULT NULL COMMENT '创建人',
  created_at bigint DEFAULT NULL COMMENT '创建时间',
  updated_at bigint DEFAULT NULL COMMENT '更新时间',
  is_deleted tinyint DEFAULT 0 COMMENT '是否删除',
  remark text COMMENT '备注',
  PRIMARY KEY (id),
  UNIQUE KEY uk_order_no (order_no),
  KEY idx_status_agent (order_status, agent_id),
  KEY idx_status_tele (order_status, telemarketer_id),
  KEY idx_schedule_date (schedule_date),
  KEY idx_visit_date (visit_date),
  KEY idx_created_at (created_at)
) ENGINE = InnoDB COMMENT = '订单主表';

CREATE TABLE IF NOT EXISTS xy_order_flow (
  id bigint NOT NULL,
  order_id bigint NOT NULL,
  action varchar(32) NOT NULL COMMENT 'record.create/record.update/dispatch/reassign/appoint/visit/visit.update/handle.close/handle.follow/handle.reschedule/reopen/archive.change/delete/admin.edit',
  from_status tinyint NOT NULL,
  to_status tinyint NOT NULL,
  operator_id bigint NOT NULL,
  operator_role varchar(64) DEFAULT NULL,
  operator_name varchar(50) DEFAULT NULL,
  owner_id bigint DEFAULT NULL,
  target_user_id bigint DEFAULT NULL,
  remark varchar(500) DEFAULT NULL,
  payload text COMMENT '本次提交字段 JSON',
  created_at bigint NOT NULL,
  PRIMARY KEY (id),
  KEY idx_order (order_id, id),
  KEY idx_action (action),
  KEY idx_operator (operator_id, created_at),
  KEY idx_target (target_user_id)
) ENGINE = InnoDB COMMENT = '订单流程流水';

CREATE TABLE IF NOT EXISTS xy_order_comment (
  id bigint NOT NULL,
  order_id bigint NOT NULL,
  step varchar(16) DEFAULT NULL,
  user_id bigint NOT NULL,
  content text NOT NULL,
  is_deleted tinyint DEFAULT 0,
  created_at bigint DEFAULT NULL,
  updated_at bigint DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_order (order_id, created_at),
  KEY idx_user (user_id)
) ENGINE = InnoDB COMMENT = '订单评论';

CREATE TABLE IF NOT EXISTS xy_order_perm (
  id bigint NOT NULL,
  role_key varchar(64) NOT NULL,
  perm_key varchar(16) NOT NULL COMMENT 'record/dispatch/appoint/visit/handle/reopen/archiveChange/delete/export/commentAdd/commentDelete/adminEdit',
  can_operate tinyint NOT NULL DEFAULT 0,
  updated_by bigint DEFAULT NULL,
  updated_at bigint DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_role_perm (role_key, perm_key)
) ENGINE = InnoDB COMMENT = '订单步骤与按钮权限';

CREATE TABLE IF NOT EXISTS xy_order_scope (
  id bigint NOT NULL,
  role_key varchar(64) NOT NULL,
  scope_type varchar(16) NOT NULL COMMENT 'all / own_record / own_agent / own_related',
  status_filter varchar(64) DEFAULT NULL,
  updated_by bigint DEFAULT NULL,
  updated_at bigint DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_role (role_key)
) ENGINE = InnoDB COMMENT = '订单数据范围';

CREATE TABLE IF NOT EXISTS xy_order_export_template (
  id bigint NOT NULL,
  name varchar(100) NOT NULL,
  attachment_id bigint NOT NULL,
  column_map text COMMENT '表头到字段映射 JSON',
  is_enabled tinyint NOT NULL DEFAULT 0,
  remark varchar(255) DEFAULT NULL,
  created_by bigint DEFAULT NULL,
  created_at bigint DEFAULT NULL,
  updated_by bigint DEFAULT NULL,
  updated_at bigint DEFAULT NULL,
  is_deleted tinyint DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_enabled (is_enabled)
) ENGINE = InnoDB COMMENT = '订单导出模板';

CREATE TABLE IF NOT EXISTS xy_order_notify_rule (
  id bigint NOT NULL,
  action varchar(32) NOT NULL,
  enabled tinyint NOT NULL DEFAULT 1,
  receiver_json text COMMENT '通知对象 JSON 数组，元素 {type,value}',
  title_template varchar(255) DEFAULT NULL,
  content_template varchar(500) DEFAULT NULL,
  remark varchar(255) DEFAULT NULL,
  updated_by bigint DEFAULT NULL,
  updated_at bigint DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_action (action)
) ENGINE = InnoDB COMMENT = '订单通知规则';

ALTER TABLE xy_admin_notice ADD COLUMN biz_type varchar(32) DEFAULT NULL COMMENT '业务类型';
ALTER TABLE xy_admin_notice ADD COLUMN biz_id bigint DEFAULT NULL COMMENT '业务ID';
ALTER TABLE xy_admin_notice ADD COLUMN link varchar(255) DEFAULT NULL COMMENT '点击跳转地址';

-- 订单状态字典改为新编码
UPDATE xy_sys_dict_data SET value = '10', label = '待派单', sort = 0 WHERE id = 17;
UPDATE xy_sys_dict_data SET value = '20', label = '待预约', sort = 1 WHERE id = 18;
UPDATE xy_sys_dict_data SET value = '30', label = '待上门', sort = 2 WHERE id = 19;
UPDATE xy_sys_dict_data SET value = '40', label = '待话务处理', sort = 3 WHERE id = 20;
UPDATE xy_sys_dict_data SET value = '50', label = '待跟进', sort = 4 WHERE id = 21;
UPDATE xy_sys_dict_data SET value = '90', label = '已完成', sort = 5 WHERE id = 22;
UPDATE xy_sys_dict_data SET value = '60', label = '未成交', sort = 6 WHERE id = 23;

-- 新增派单员角色
INSERT INTO xy_admin_role (id, name, `key`, data_scope, custom_depts, pid, level, tree, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (12, '派单员', 'dispatcher', 1, '[]', 0, 1, '0', 5, 1, '负责订单派单与改派', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

-- 旧角色下的人员改绑：收单员管理员转派单员，财务文员转管理员
UPDATE xy_admin_user_role SET role_id = 12 WHERE role_id = 8;
UPDATE xy_admin_user_role SET role_id = 6 WHERE role_id = 9;
DELETE FROM xy_admin_role_menu WHERE role_id IN (8, 9);
DELETE FROM xy_admin_role WHERE id IN (8, 9);

-- 删除旧订单菜单
DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT id FROM xy_admin_menu WHERE path LIKE '%biz-order%' OR component LIKE '%biz-order%');
DELETE FROM xy_admin_menu WHERE path LIKE '%biz-order%' OR component LIKE '%biz-order%';

-- 新菜单：订单管理目录
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9001, 0, 1, '订单管理', 'OrderDir', '/order', '', '', 'mdi:clipboard-text-outline', 0, 0, '', '', '', 0, 0, 0, '', '', 0, 0, 2, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
-- 订单列表与三个独立查询页
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9002, 9001, 2, '订单列表', 'OrderManage', 'order/manage/index', '/order/manage/index', '', '', 0, 0, '', '', '["GET /admin/order/list","GET /admin/order/view"]', 0, 0, 0, '', '/order', 0, 0, 1, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9003, 9001, 2, '待跟进', 'OrderFollow', 'order/follow', '/order/manage/follow/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 2, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9004, 9001, 2, '未成交', 'OrderClosed', 'order/closed', '/order/manage/closed/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 3, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9005, 9001, 2, '已完成', 'OrderCompleted', 'order/completed', '/order/manage/completed/index', '', '', 0, 0, '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order', 0, 0, 4, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
-- 订单配置目录
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9006, 9001, 1, '订单配置', 'OrderConfigDir', '/order/config', '', '', '', 0, 0, '', '', '', 0, 0, 0, '', '', 0, 0, 5, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9007, 9006, 2, '权限配置', 'OrderPermConfig', 'order/config/perm', '/order/config/perm/index', '', '', 0, 0, '', '', '["GET /admin/order/config","POST /admin/order/config/scope/save","POST /admin/order/config/perm/save"]', 0, 0, 0, '', '/order', 0, 0, 1, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9008, 9006, 2, '导出模板', 'OrderTemplateConfig', 'order/config/template', '/order/config/template/index', '', '', 0, 0, '', '', '["GET /admin/order/template/list","POST /admin/order/template/upload","POST /admin/order/template/enable","POST /admin/order/template/delete","GET /admin/order/template/download"]', 0, 0, 0, '', '/order', 0, 0, 2, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9009, 9006, 2, '通知规则', 'OrderNotifyConfig', 'order/config/notify', '/order/config/notify/index', '', '', 0, 0, '', '', '["GET /admin/order/notify/rule/list","POST /admin/order/notify/rule/save"]', 0, 0, 0, '', '/order', 0, 0, 3, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
-- 订单列表按钮权限
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9101, 9002, 3, '录单', 'OrderRecord', '', '', '', '', 0, 0, '', '', '["POST /admin/order/record/save"]', 0, 0, 0, '', '', 0, 0, 1, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9102, 9002, 3, '派单', 'OrderDispatch', '', '', '', '', 0, 0, '', '', '["POST /admin/order/dispatch","POST /admin/order/reassign","GET /admin/order/dispatch/board","GET /admin/order/agents"]', 0, 0, 0, '', '', 0, 0, 2, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9103, 9002, 3, '预约', 'OrderAppoint', '', '', '', '', 0, 0, '', '', '["POST /admin/order/appoint"]', 0, 0, 0, '', '', 0, 0, 3, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9104, 9002, 3, '上门', 'OrderVisit', '', '', '', '', 0, 0, '', '', '["POST /admin/order/visit"]', 0, 0, 0, '', '', 0, 0, 4, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9105, 9002, 3, '话务处理', 'OrderHandle', '', '', '', '', 0, 0, '', '', '["POST /admin/order/handle"]', 0, 0, 0, '', '', 0, 0, 5, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9106, 9002, 3, '激活', 'OrderReopen', '', '', '', '', 0, 0, '', '', '["POST /admin/order/reopen","POST /admin/order/archive/change"]', 0, 0, 0, '', '', 0, 0, 6, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9107, 9002, 3, '删除', 'OrderDelete', '', '', '', '', 0, 0, '', '', '["POST /admin/order/delete"]', 0, 0, 0, '', '', 0, 0, 7, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9108, 9002, 3, '导出', 'OrderExport', '', '', '', '', 0, 0, '', '', '["GET /admin/order/export"]', 0, 0, 0, '', '', 0, 0, 8, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, resource, icon, hidden, keep_alive, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time) VALUES (9109, 9002, 3, '修改', 'OrderAdminEdit', '', '', '', '', 0, 0, '', '', '["POST /admin/order/admin/save"]', 0, 0, 0, '', '', 0, 0, 9, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

-- 菜单授权：超管、管理员、话务员、收单员、派单员
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 1, id FROM xy_admin_menu WHERE id BETWEEN 9001 AND 9009 OR id BETWEEN 9101 AND 9109;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 6, id FROM xy_admin_menu WHERE id BETWEEN 9001 AND 9009 OR id BETWEEN 9101 AND 9109;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 7, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9101, 9105, 9106, 9108);
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 11, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9103, 9104);
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT 12, id FROM xy_admin_menu WHERE id IN (9001, 9002, 9003, 9004, 9005, 9102, 9108);

-- 数据范围种子
INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES (1, 'telemarketer', 'own_record', NULL, 0, UNIX_TIMESTAMP());
INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES (2, 'dispatcher', 'all', NULL, 0, UNIX_TIMESTAMP());
INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES (3, 'agent', 'own_agent', '20,30,90', 0, UNIX_TIMESTAMP());
INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES (4, 'admin', 'all', NULL, 0, UNIX_TIMESTAMP());
INSERT INTO xy_order_scope (id, role_key, scope_type, status_filter, updated_by, updated_at) VALUES (5, 'super_admin', 'all', NULL, 0, UNIX_TIMESTAMP());

-- 步骤与按钮权限种子
INSERT INTO xy_order_perm (id, role_key, perm_key, can_operate, updated_by, updated_at) VALUES
(101, 'telemarketer', 'record', 1, 0, UNIX_TIMESTAMP()),
(102, 'dispatcher', 'dispatch', 1, 0, UNIX_TIMESTAMP()),
(103, 'agent', 'appoint', 1, 0, UNIX_TIMESTAMP()),
(104, 'agent', 'visit', 1, 0, UNIX_TIMESTAMP()),
(105, 'telemarketer', 'handle', 1, 0, UNIX_TIMESTAMP()),
(106, 'telemarketer', 'reopen', 1, 0, UNIX_TIMESTAMP()),
(107, 'telemarketer', 'archiveChange', 1, 0, UNIX_TIMESTAMP()),
(108, 'telemarketer', 'delete', 1, 0, UNIX_TIMESTAMP()),
(109, 'dispatcher', 'export', 1, 0, UNIX_TIMESTAMP()),
(110, 'telemarketer', 'commentAdd', 1, 0, UNIX_TIMESTAMP()),
(111, 'dispatcher', 'commentAdd', 1, 0, UNIX_TIMESTAMP()),
(112, 'agent', 'commentAdd', 1, 0, UNIX_TIMESTAMP()),
(113, 'admin', 'adminEdit', 1, 0, UNIX_TIMESTAMP());

-- 通知规则种子
INSERT INTO xy_order_notify_rule (id, action, enabled, receiver_json, title_template, content_template, remark, updated_by, updated_at) VALUES
(1, 'record.create', 1, '[{"type":"role","value":"dispatcher"}]', '新订单待派单', '订单 {orderNo}（{customerName}）已录单，等待派单', '', 0, UNIX_TIMESTAMP()),
(2, 'dispatch', 1, '[{"type":"agent"}]', '新订单待预约', '订单 {orderNo}（{customerName}）已派给你，请及时预约', '', 0, UNIX_TIMESTAMP()),
(3, 'reassign', 1, '[{"type":"agent"}]', '订单已改派给你', '订单 {orderNo}（{customerName}）已改派给你', '', 0, UNIX_TIMESTAMP()),
(4, 'appoint', 1, '[{"type":"creator"}]', '预约结果：{statusName}', '订单 {orderNo}（{customerName}）预约结果：{statusName}', '', 0, UNIX_TIMESTAMP()),
(5, 'visit', 1, '[{"type":"creator"}]', '上门结果：{statusName}', '订单 {orderNo}（{customerName}）上门结果：{statusName}', '', 0, UNIX_TIMESTAMP()),
(6, 'handle.reschedule', 1, '[{"type":"role","value":"dispatcher"}]', '二次排单待派单', '订单 {orderNo}（{customerName}）二次排单，等待重新派单', '', 0, UNIX_TIMESTAMP()),
(7, 'reopen', 1, '[{"type":"role","value":"dispatcher"}]', '订单已激活', '订单 {orderNo}（{customerName}）已激活，等待派单', '', 0, UNIX_TIMESTAMP()),
(8, 'admin.edit', 0, '[{"type":"handler"}]', '订单被修改', '订单 {orderNo} 被 {operator} 修改', '', 0, UNIX_TIMESTAMP());
