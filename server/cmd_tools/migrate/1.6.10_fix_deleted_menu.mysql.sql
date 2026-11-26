-- 修正已删除订单菜单：挂在订单管理目录下，字段对齐其它订单页
DELETE FROM xy_admin_role_menu WHERE menu_id = 9010;
DELETE FROM xy_admin_menu WHERE id = 9010;
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time)
VALUES (9010, 9001, 2, '已删除订单', 'OrderDeleted', 'deleted', '/order/manage/deleted/index', '', '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order/manage/index', 0, 0, 20, 1, '', 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT IGNORE INTO xy_admin_role_menu (role_id, menu_id) SELECT id, 9010 FROM xy_admin_role WHERE id IN (1, 6);
