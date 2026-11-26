-- 通知内容模板补充订单号、客户姓名、电话号码
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）已录单，等待派单' WHERE action = 'record.create';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）已派给你，请及时预约' WHERE action = 'dispatch';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）已改派给你' WHERE action = 'reassign';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）预约结果：{statusName}' WHERE action = 'appoint';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）上门结果：{statusName}' WHERE action = 'visit';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）二次排单，等待重新派单' WHERE action = 'handle.reschedule';
UPDATE xy_order_notify_rule SET content_template = '订单 {orderNo}（{customerName}，{phone}）已激活，等待派单' WHERE action = 'reopen';
