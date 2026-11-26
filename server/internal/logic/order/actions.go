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
	of "xygo/internal/consts/orderflow"
	"xygo/internal/model/entity"
	in "xygo/internal/model/input/orderin"
)

// buildActions 计算当前用户对该订单可执行的动作
func buildActions(cfg *PermConfig, role string, userId int64, order *entity.Order, hasAppoint bool) []in.ActionItem {
	items := make([]in.ActionItem, 0, 8)

	add := func(code, label string, ok bool, reason string) {
		items = append(items, in.ActionItem{Code: code, Label: label, Enabled: ok, Reason: reason})
	}

	visible := cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId)
	admin := IsAdminRole(role)

	// 已删除订单只保留查看和管理员修改
	if order.IsDeleted == 1 {
		ok := cfg.CanDo(role, of.PermAdminEdit)
		return []in.ActionItem{{Code: "adminEdit", Label: "修改", Enabled: ok, Reason: pickReason(ok, "仅管理员可修改已删除订单")}}
	}

	// 修改资料
	if order.OrderStatus == of.StatusPendingDispatch {
		ok := cfg.CanDo(role, of.PermRecord) && (admin || (role == "telemarketer" && order.TelemarketerId == userId))
		reason := ""
		if !ok {
			reason = "仅录单话务员可在待派单状态修改"
		}
		add("recordUpdate", "修改资料", ok, reason)
	}

	// 派单：只给派单员与管理员，避免权限配错时收单员也能派
	if order.OrderStatus == of.StatusPendingDispatch {
		ok := cfg.CanDo(role, of.PermDispatch) && (admin || role == of.RoleDispatcher)
		add("dispatch", "派单", ok, pickReason(ok, "仅派单员可派单"))
	}

	// 改派：只给派单员与管理员
	if order.OrderStatus == of.StatusPendingAppoint {
		ok := cfg.CanDo(role, of.PermDispatch) && (admin || role == of.RoleDispatcher) && !hasAppoint
		reason := ""
		if !ok && hasAppoint {
			reason = "收单员已填写预约，不能改派"
		} else if !ok {
			reason = "仅派单员可改派"
		}
		add("reassign", "改派", ok, reason)
	}

	// 预约
	if order.OrderStatus == of.StatusPendingAppoint {
		ok := cfg.CanDo(role, of.PermAppoint) && (admin || order.AgentId == userId)
		add("appoint", "预约", ok, pickReason(ok, "仅当前收单员可预约"))
	}

	// 上门
	if order.OrderStatus == of.StatusPendingVisit {
		ok := cfg.CanDo(role, of.PermVisit) && (admin || order.AgentId == userId)
		add("visit", "上门", ok, pickReason(ok, "仅当前收单员可上门"))
	}

	// 编辑完工
	if order.OrderStatus == of.StatusCompleted {
		ok := cfg.CanDo(role, of.PermVisit) && (admin || order.AgentId == userId)
		add("visitUpdate", "编辑完工", ok, pickReason(ok, "仅当前收单员可编辑完工信息"))
	}

	// 话务处理
	if order.OrderStatus == of.StatusPendingHandle {
		ok := cfg.CanDo(role, of.PermHandle) && (admin || order.TelemarketerId == userId)
		add("handle", "处理", ok, pickReason(ok, "仅录单话务员可处理"))
	}

	// 激活
	if order.OrderStatus == of.StatusPendingFollow || order.OrderStatus == of.StatusClosed {
		ok := cfg.CanDo(role, of.PermReopen) && (admin || order.TelemarketerId == userId)
		add("reopen", "激活", ok, pickReason(ok, "仅录单话务员可激活"))
		okChange := cfg.CanDo(role, of.PermArchiveChange) && (admin || order.TelemarketerId == userId)
		add("archiveChange", "状态互转", okChange, pickReason(okChange, "仅录单话务员可互转"))
	}

	// 删除
	if visible {
		ok := cfg.CanDo(role, of.PermDelete)
		if ok && !admin {
			ok = order.TelemarketerId == userId && order.OrderStatus == of.StatusPendingDispatch
		}
		add("delete", "删除", ok, pickReason(ok, "仅管理员或录单人在派单前可删除"))
	}

	// 修改
	ok := cfg.CanDo(role, of.PermAdminEdit)
	add("adminEdit", "修改", ok, pickReason(ok, "仅管理员可修改"))

	return items
}

func pickReason(ok bool, reason string) string {
	if ok {
		return ""
	}
	return reason
}