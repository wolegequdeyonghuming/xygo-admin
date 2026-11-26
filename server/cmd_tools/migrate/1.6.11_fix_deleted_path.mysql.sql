-- 修正已删除订单菜单路径挂在订单列表下
UPDATE xy_admin_menu SET path = 'manage/deleted' WHERE id = 9010;
