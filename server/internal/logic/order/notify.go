// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package order

import (
	"context"
	"strconv"
	"strings"
	"time"

	"github.com/gogf/gf/v2/encoding/gjson"
	"github.com/gogf/gf/v2/frame/g"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	"xygo/internal/websocket"
)

// notifyReceiver 通知对象
type notifyReceiver struct {
	Type  string `json:"type"`
	Value string `json:"value"`
}

// notifyAction 按规则发送订单通知，接收人需通过可见性校验
func notifyAction(ctx context.Context, action string, order *entity.Order, from, to int, remark string) {
	defer func() {
		_ = recover()
	}()

	var rule entity.OrderNotifyRule
	one, err := dao.OrderNotifyRule.Ctx(ctx).Where("action", action).Where("enabled", 1).One()
	if err != nil || one == nil {
		return
	}
	if err := one.Struct(&rule); err != nil {
		return
	}
	var receivers []notifyReceiver
	if rule.ReceiverJson != "" {
		_ = gjson.Unmarshal([]byte(rule.ReceiverJson), &receivers)
	}

	userIds := resolveReceivers(ctx, receivers, order)
	if len(userIds) == 0 {
		return
	}

	cfg, err := LoadPermConfig(ctx)
	if err != nil {
		return
	}

	title := renderTemplate(ctx, rule.TitleTemplate, action, order, to, remark)
	content := renderTemplate(ctx, rule.ContentTemplate, action, order, to, remark)
	statusName := of.StatusNameMap[to]
	if statusName == "" {
		statusName = "—"
	}
	title = strings.ReplaceAll(title, "{statusName}", statusName)
	content = strings.ReplaceAll(content, "{statusName}", statusName)

	now := time.Now().Unix()
	for _, uid := range userIds {
		// 接收人必须有该订单的可见性
		role := userRoleKey(ctx, uid)
		if role == "" {
			continue
		}
		if !cfg.MatchScope(role, uid, to, order.TelemarketerId, order.AgentId) {
			continue
		}
		id := time.Now().UnixNano()
		_, err := dao.AdminNotice.Ctx(ctx).Data(g.Map{
			"id":          id,
			"title":       title,
			"type":        1,
			"content":     content,
			"tag":         "info",
			"sender_id":   0,
			"receiver_id": uid,
			"status":      1,
			"sort":        0,
			"biz_type":    "order",
			"biz_id":      order.Id,
			"link":        "/order/manage/index?orderId=" + g.NewVar(order.Id).String(),
			"created_at":  now,
			"updated_at":  now,
		}).Insert()
		if err != nil {
			continue
		}
		websocket.SendToUser("admin", uint64(uid), &websocket.WsResponse{
			Event: "notice",
			Data: g.Map{
				"id":    id,
				"title": title,
				"type":  1,
				"tag":   "info",
				"link":  "/order/manage/index?orderId=" + g.NewVar(order.Id).String(),
			},
		})
	}
}

// resolveReceivers 解析通知对象为用户 ID 列表
func resolveReceivers(ctx context.Context, receivers []notifyReceiver, order *entity.Order) []int64 {
	set := make(map[int64]bool)
	add := func(id int64) {
		if id > 0 {
			set[id] = true
		}
	}
	for _, r := range receivers {
		switch r.Type {
		case "creator":
			add(order.TelemarketerId)
		case "agent":
			add(order.AgentId)
		case "dispatcher":
			add(order.DispatcherId)
		case "handler":
			add(order.HandlerId)
		case "user":
			if id, err := strconv.ParseInt(strings.TrimSpace(r.Value), 10, 64); err == nil {
				add(id)
			}
		case "role":
			for _, id := range roleUsers(ctx, r.Value) {
				add(id)
			}
		}
	}
	result := make([]int64, 0, len(set))
	for id := range set {
		result = append(result, id)
	}
	return result
}

// roleUsers 按角色取启用用户
func roleUsers(ctx context.Context, roleKey string) []int64 {
	var rows []struct {
		UserId int64 `json:"user_id"`
	}
	_ = dao.AdminUserRole.Ctx(ctx).As("aur").
		LeftJoin(dao.AdminRole.Table()+" r", "r.id = aur.role_id").
		LeftJoin(dao.AdminUser.Table()+" u", "u.id = aur.user_id").
		Where("r.key", roleKey).
		Where("r.status", 1).
		Where("u.status", 1).
		Fields("aur.user_id").Scan(&rows)
	ids := make([]int64, 0, len(rows))
	for _, r := range rows {
		ids = append(ids, r.UserId)
	}
	return ids
}

// userRoleKey 取用户角色
func userRoleKey(ctx context.Context, userId int64) string {
	one, err := dao.AdminUserRole.Ctx(ctx).As("aur").
		LeftJoin(dao.AdminRole.Table()+" r", "r.id = aur.role_id").
		Where("aur.user_id", userId).
		Fields("r.key").One()
	if err != nil || one == nil {
		return ""
	}
	return one["key"].String()
}

// renderTemplate 渲染通知文案变量
func renderTemplate(ctx context.Context, tpl string, action string, order *entity.Order, to int, remark string) string {
	if tpl == "" {
		tpl = of.ActionNameMap[action] + "：{orderNo}"
	}
	replacer := strings.NewReplacer(
		"{orderNo}", order.OrderNo,
		"{customerName}", order.CustomerName,
		"{phone}", order.ContactPhone,
		"{operator}", "",
		"{reason}", remark,
	)
	return replacer.Replace(tpl)
}