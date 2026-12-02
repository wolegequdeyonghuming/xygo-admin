-- 恢复帮助中心父菜单（此前被孤儿菜单清理误删），并授权
INSERT IGNORE INTO xy_admin_menu (id, parent_id, type, title, name, path, component, icon, hidden, keep_alive, sort, status, perms, redirect, frame_src, show_badge, badge_text, active_path, hide_tab, is_full_page, created_by, updated_by, create_time, update_time)
VALUES (972, 0, 1, '帮助中心', 'HelpDir', '/help', '', 'mdi:help-circle-outline', 0, 0, 90, 1, '', '', '', 0, '', '', 0, 0, 0, 0, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());
INSERT IGNORE INTO xy_admin_role_menu (role_id, menu_id) SELECT id, 972 FROM xy_admin_role;
