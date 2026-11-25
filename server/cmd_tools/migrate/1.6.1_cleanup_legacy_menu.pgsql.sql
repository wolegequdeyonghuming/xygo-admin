-- 清理遗留订单菜单与孤儿按钮（parent_id = 0 的根菜单不参与孤儿判定）
DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT id FROM xy_admin_menu WHERE id <> 9001 AND (path = '/order' OR name LIKE 'BizOrder%' OR title LIKE '%订单主表%'));
DELETE FROM xy_admin_menu WHERE id <> 9001 AND (path = '/order' OR name LIKE 'BizOrder%' OR title LIKE '%订单主表%');
DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT m.id FROM xy_admin_menu m LEFT JOIN xy_admin_menu p ON p.id = m.parent_id WHERE m.parent_id <> 0 AND p.id IS NULL);
DELETE FROM xy_admin_menu m WHERE m.parent_id <> 0 AND NOT EXISTS (SELECT 1 FROM xy_admin_menu p WHERE p.id = m.parent_id);
