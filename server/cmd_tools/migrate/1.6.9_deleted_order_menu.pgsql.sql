INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, hidden, keep_alive, sort, status, perms, create_time, update_time)
VALUES (9010, 9002, 1, '已删除订单', 'OrderDeleted', 'deleted', '/order/manage/deleted/index', '', 0, 1, 20, 1, '', EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int)
ON CONFLICT DO NOTHING;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT id, 9010 FROM xy_admin_role WHERE id IN (1, 6) ON CONFLICT DO NOTHING;
