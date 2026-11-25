-- 清理遗留订单菜单与孤儿按钮（parent_id = 0 的根菜单不参与孤儿判定）
DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT id FROM (SELECT id FROM xy_admin_menu WHERE id <> 9001 AND (path = '/order' OR name LIKE 'BizOrder%' OR title LIKE '%订单主表%')) AS t);
DELETE FROM xy_admin_menu WHERE id IN (SELECT id FROM (SELECT id FROM xy_admin_menu WHERE id <> 9001 AND (path = '/order' OR name LIKE 'BizOrder%' OR title LIKE '%订单主表%')) AS t);
DELETE FROM xy_admin_role_menu WHERE menu_id IN (SELECT id FROM (SELECT m.id FROM xy_admin_menu m LEFT JOIN xy_admin_menu p ON p.id = m.parent_id WHERE m.parent_id <> 0 AND p.id IS NULL) AS t);
DELETE FROM xy_admin_menu WHERE id IN (SELECT id FROM (SELECT m.id FROM xy_admin_menu m LEFT JOIN xy_admin_menu p ON p.id = m.parent_id WHERE m.parent_id <> 0 AND p.id IS NULL) AS t);
