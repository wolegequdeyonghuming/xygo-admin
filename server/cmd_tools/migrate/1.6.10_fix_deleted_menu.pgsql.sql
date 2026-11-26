DELETE FROM xy_admin_role_menu WHERE menu_id = 9010;
DELETE FROM xy_admin_menu WHERE id = 9010;
INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, redirect, frame_src, perms, is_frame, affix, show_badge, badge_text, active_path, hide_tab, is_full_page, sort, status, remark, created_by, updated_by, create_time, update_time)
VALUES (9010, 9001, 2, '已删除订单', 'OrderDeleted', 'deleted', '/order/manage/deleted/index', '', '', '', '["GET /admin/order/list"]', 0, 0, 0, '', '/order/manage/index', 0, 0, 20, 1, '', 0, 0, EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int);
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT id, 9010 FROM xy_admin_role WHERE id IN (1, 6) ON CONFLICT DO NOTHING;
