-- 订单按钮菜单统一授权给订单相关角色，业务权限由逻辑层判断
INSERT INTO xy_admin_role_menu (role_id, menu_id)
SELECT r.id, m.id
FROM xy_admin_role r
JOIN xy_admin_menu m ON TRUE
WHERE r.id IN (1, 6, 7, 11, 12)
  AND ((m.id BETWEEN 9001 AND 9009) OR (m.id BETWEEN 9101 AND 9109))
ON CONFLICT DO NOTHING;
