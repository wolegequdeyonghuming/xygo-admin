-- 已删除订单菜单（xy_admin_menu 实际字段）
INSERT IGNORE INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, hidden, keep_alive, sort, status, perms, create_time, update_time)
VALUES (9010, 9002, 1, '已删除订单', 'OrderDeleted', 'deleted', '/order/manage/deleted/index', '', 0, 1, 20, 1, '', UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT IGNORE INTO xy_admin_role_menu (role_id, menu_id) SELECT id, 9010 FROM xy_admin_role WHERE id IN (1, 6);
