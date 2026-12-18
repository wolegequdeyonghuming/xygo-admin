INSERT INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, hidden, keep_alive, sort, status, perms, redirect, frame_src, show_badge, badge_text, active_path, hide_tab, is_full_page, created_by, updated_by, create_time, update_time)
VALUES
(9900, 60, 2, '版本管理', 'AppVersion', 'app-version', '/system/app-version/index', 'mdi:cellphone-arrow-down', 0, 0, 4, 1, '["GET /admin/app/version/list"]', '', '', 0, '', '', 0, 0, 0, 0, EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int),
(9901, 9900, 3, '上传/保存', 'save', '', '', '', 0, 0, 1, 1, '["POST /admin/app/version/save","POST /admin/app/version/upload"]', '', '', 0, '', '', 0, 0, 0, 0, EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int),
(9902, 9900, 3, '删除', 'delete', '', '', '', 0, 0, 2, 1, '["POST /admin/app/version/delete"]', '', '', 0, '', '', 0, 0, 0, 0, EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int),
(9903, 9900, 3, '设为当前', 'setCurrent', '', '', '', 0, 0, 3, 1, '["POST /admin/app/version/setCurrent"]', '', '', 0, '', '', 0, 0, 0, 0, EXTRACT(EPOCH FROM NOW())::int, EXTRACT(EPOCH FROM NOW())::int)
ON CONFLICT DO NOTHING;
INSERT INTO xy_admin_role_menu (role_id, menu_id) SELECT r.id, m.id FROM xy_admin_role r JOIN xy_admin_menu m ON m.id BETWEEN 9900 AND 9903 WHERE r.id IN (1, 6) ON CONFLICT DO NOTHING;
