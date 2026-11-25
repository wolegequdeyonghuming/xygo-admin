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
	"github.com/gogf/gf/v2/errors/gerror"

	of "xygo/internal/consts/orderflow"
)

// Spec 描述一个流程动作的约束
type Spec struct {
	Action string  // 动作码
	From   []int   // 允许的起始状态
	Perm   string  // 对应的权限键
	Keep   bool    // true 表示状态不变（原地保存）
}

var actionSpecs = map[string]Spec{
	of.ActionRecordCreate:     {Action: of.ActionRecordCreate, From: nil, Perm: of.PermRecord},
	of.ActionRecordUpdate:     {Action: of.ActionRecordUpdate, From: []int{of.StatusPendingDispatch}, Perm: of.PermRecord, Keep: true},
	of.ActionDispatch:         {Action: of.ActionDispatch, From: []int{of.StatusPendingDispatch}, Perm: of.PermDispatch},
	of.ActionReassign:         {Action: of.ActionReassign, From: []int{of.StatusPendingAppoint}, Perm: of.PermDispatch, Keep: true},
	of.ActionAppoint:          {Action: of.ActionAppoint, From: []int{of.StatusPendingAppoint}, Perm: of.PermAppoint},
	of.ActionVisit:            {Action: of.ActionVisit, From: []int{of.StatusPendingVisit}, Perm: of.PermVisit},
	of.ActionVisitUpdate:      {Action: of.ActionVisitUpdate, From: []int{of.StatusCompleted}, Perm: of.PermVisit, Keep: true},
	of.ActionHandleClose:      {Action: of.ActionHandleClose, From: []int{of.StatusPendingHandle}, Perm: of.PermHandle},
	of.ActionHandleFollow:     {Action: of.ActionHandleFollow, From: []int{of.StatusPendingHandle, of.StatusClosed}, Perm: of.PermHandle},
	of.ActionHandleReschedule: {Action: of.ActionHandleReschedule, From: []int{of.StatusPendingHandle, of.StatusPendingFollow, of.StatusClosed}, Perm: of.PermHandle},
	of.ActionReopen:           {Action: of.ActionReopen, From: []int{of.StatusPendingFollow, of.StatusClosed}, Perm: of.PermReopen},
	of.ActionArchiveChange:    {Action: of.ActionArchiveChange, From: []int{of.StatusPendingFollow, of.StatusClosed}, Perm: of.PermArchiveChange, Keep: true},
	of.ActionDelete:           {Action: of.ActionDelete, From: []int{of.StatusPendingDispatch, of.StatusPendingAppoint, of.StatusPendingVisit, of.StatusPendingHandle, of.StatusPendingFollow, of.StatusClosed, of.StatusCompleted}, Perm: of.PermDelete},
	of.ActionAdminEdit:        {Action: of.ActionAdminEdit, From: []int{of.StatusPendingDispatch, of.StatusPendingAppoint, of.StatusPendingVisit, of.StatusPendingHandle, of.StatusPendingFollow, of.StatusClosed, of.StatusCompleted}, Perm: of.PermAdminEdit},
}

// SpecOf 取动作约束
func SpecOf(action string) (Spec, bool) {
	spec, ok := actionSpecs[action]
	return spec, ok
}

// AllowedFrom 判断动作是否允许从该状态发起
func AllowedFrom(action string, status int) bool {
	spec, ok := SpecOf(action)
	if !ok {
		return false
	}
	if len(spec.From) == 0 {
		// 仅新建，如录单
		return false
	}
	for _, from := range spec.From {
		if from == status {
			return true
		}
	}
	return false
}

// ResolveStatus 计算动作执行后的目标状态。
// result 用于预约与上门：1 成功或成交，2 失败或未成交，0 表示暂存。
func ResolveStatus(action string, status int, result int) (int, error) {
	spec, ok := SpecOf(action)
	if !ok {
		return status, gerror.Newf("未知的订单动作：%s", action)
	}
	if spec.Keep {
		return status, nil
	}
	switch action {
	case of.ActionDispatch, of.ActionReassign:
		return of.StatusPendingAppoint, nil
	case of.ActionAppoint:
		switch result {
		case 1:
			return of.StatusPendingVisit, nil
		case 2:
			return of.StatusPendingHandle, nil
		default:
			return of.StatusPendingAppoint, nil
		}
	case of.ActionVisit:
		switch result {
		case 1:
			return of.StatusCompleted, nil
		case 2:
			return of.StatusPendingHandle, nil
		default:
			return of.StatusPendingVisit, nil
		}
	case of.ActionHandleClose:
		return of.StatusClosed, nil
	case of.ActionHandleFollow:
		return of.StatusPendingFollow, nil
	case of.ActionHandleReschedule, of.ActionReopen:
		return of.StatusPendingDispatch, nil
	}
	return status, nil
}

// ValidateTransition 校验动作从当前状态执行是否合法
func ValidateTransition(action string, status int, result int) (int, error) {
	if !AllowedFrom(action, status) {
		return status, gerror.Newf("当前订单状态为「%s」，不能执行该操作", of.StatusNameMap[status])
	}
	return ResolveStatus(action, status, result)
}

// IsBackToDispatch 判断目标状态是否回到待派单（需要清空当前归属与快照）
func IsBackToDispatch(to int) bool {
	return to == of.StatusPendingDispatch
}