-- 修正订单菜单子路径，避免与父目录重复拼接
UPDATE xy_admin_menu SET path = 'manage/index' WHERE id = 9002;
UPDATE xy_admin_menu SET path = 'follow', active_path = '/order/manage/index' WHERE id = 9003;
UPDATE xy_admin_menu SET path = 'closed', active_path = '/order/manage/index' WHERE id = 9004;
UPDATE xy_admin_menu SET path = 'completed', active_path = '/order/manage/index' WHERE id = 9005;
UPDATE xy_admin_menu SET path = 'perm', active_path = '/order/config/perm' WHERE id = 9007;
UPDATE xy_admin_menu SET path = 'template', active_path = '/order/config/perm' WHERE id = 9008;
UPDATE xy_admin_menu SET path = 'notify', active_path = '/order/config/perm' WHERE id = 9009;
