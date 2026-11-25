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
	"time"

	"github.com/gogf/gf/v2/frame/g"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	in "xygo/internal/model/input/orderin"
)

// NotifyRuleList 通知规则列表
func (s *sOrder) NotifyRuleList(ctx context.Context) ([]in.NotifyRuleItem, error) {
	var rows []entity.OrderNotifyRule
	if err := dao.OrderNotifyRule.Ctx(ctx).OrderAsc("id").Scan(&rows); err != nil {
		return nil, err
	}
	list := make([]in.NotifyRuleItem, 0, len(rows))
	for _, r := range rows {
		item := in.NotifyRuleItem{
			Id:              r.Id,
			Action:          r.Action,
			ActionName:      of.ActionNameMap[r.Action],
			Enabled:         r.Enabled,
			ReceiverJson:    r.ReceiverJson,
			TitleTemplate:   r.TitleTemplate,
			ContentTemplate: r.ContentTemplate,
			Remark:          r.Remark,
		}
		if item.ActionName == "" {
			item.ActionName = r.Action
		}
		list = append(list, item)
	}
	return list, nil
}

// NotifyRuleSave 保存通知规则
func (s *sOrder) NotifyRuleSave(ctx context.Context, req *in.NotifyRuleSaveInp) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可配置通知规则")
	}
	data := g.Map{
		"enabled":          req.Enabled,
		"receiver_json":    req.ReceiverJson,
		"title_template":   req.TitleTemplate,
		"content_template": req.ContentTemplate,
		"remark":           req.Remark,
		"updated_by":       currentUserId(ctx),
		"updated_at":       time.Now().Unix(),
	}
	count, err := dao.OrderNotifyRule.Ctx(ctx).Where("action", req.Action).Count()
	if err != nil {
		return err
	}
	if count > 0 {
		_, err = dao.OrderNotifyRule.Ctx(ctx).Where("action", req.Action).Data(data).Update()
		return err
	}
	data["id"] = time.Now().UnixNano()
	data["action"] = req.Action
	_, err = dao.OrderNotifyRule.Ctx(ctx).Data(data).Insert()
	return err
}
// OrderConfig 读取订单配置：角色、权限、数据范围
func (s *sOrder) OrderConfig(ctx context.Context) (*in.ConfigModel, error) {
	if !IsAdminRole(currentRole(ctx)) {
		return nil, permDenied("仅管理员可查看订单配置")
	}
	var roles []in.RoleItem
	if err := dao.AdminRole.Ctx(ctx).Fields("id,name,key").Where("status", 1).OrderAsc("id").Scan(&roles); err != nil {
		return nil, err
	}
	var perms []in.PermItem
	var permRows []struct {
		RoleKey    string `json:"role_key"`
		PermKey    string `json:"perm_key"`
		CanOperate int    `json:"can_operate"`
	}
	if err := dao.OrderPerm.Ctx(ctx).Fields("role_key,perm_key,can_operate").Scan(&permRows); err != nil {
		return nil, err
	}
	for _, p := range permRows {
		perms = append(perms, in.PermItem{RoleKey: p.RoleKey, PermKey: p.PermKey, CanOperate: p.CanOperate})
	}
	var scopes []in.ScopeItem
	var scopeRows []struct {
		RoleKey      string `json:"role_key"`
		ScopeType    string `json:"scope_type"`
		StatusFilter string `json:"status_filter"`
	}
	if err := dao.OrderScope.Ctx(ctx).Fields("role_key,scope_type,status_filter").Scan(&scopeRows); err != nil {
		return nil, err
	}
	for _, sc := range scopeRows {
		scopes = append(scopes, in.ScopeItem{RoleKey: sc.RoleKey, ScopeType: sc.ScopeType, StatusFilter: sc.StatusFilter})
	}
	return &in.ConfigModel{Roles: roles, Perms: perms, Scopes: scopes}, nil
}

// SaveScope 保存单个角色的数据范围
func (s *sOrder) SaveScope(ctx context.Context, req *in.ScopeSaveInp) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可修改订单配置")
	}
	now := time.Now().Unix()
	count, err := dao.OrderScope.Ctx(ctx).Where("role_key", req.RoleKey).Count()
	if err != nil {
		return err
	}
	data := g.Map{
		"scope_type":    req.ScopeType,
		"status_filter": req.StatusFilter,
		"updated_by":    currentUserId(ctx),
		"updated_at":    now,
	}
	if count > 0 {
		_, err = dao.OrderScope.Ctx(ctx).Where("role_key", req.RoleKey).Data(data).Update()
		invalidatePermCache()
		return err
	}
	data["id"] = now
	data["role_key"] = req.RoleKey
	_, err = dao.OrderScope.Ctx(ctx).Data(data).Insert()
	invalidatePermCache()
	return err
}

// SavePerm 批量保存权限
func (s *sOrder) SavePerm(ctx context.Context, req *in.PermSaveInp) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可修改订单配置")
	}
	now := time.Now().Unix()
	for _, item := range req.Items {
		count, err := dao.OrderPerm.Ctx(ctx).Where("role_key", item.RoleKey).Where("perm_key", item.PermKey).Count()
		if err != nil {
			return err
		}
		data := g.Map{
			"can_operate": item.CanOperate,
			"updated_by":  currentUserId(ctx),
			"updated_at":  now,
		}
		if count > 0 {
			if _, err := dao.OrderPerm.Ctx(ctx).Where("role_key", item.RoleKey).Where("perm_key", item.PermKey).Data(data).Update(); err != nil {
				return err
			}
			continue
		}
		data["id"] = now + int64(len(item.RoleKey))
		data["role_key"] = item.RoleKey
		data["perm_key"] = item.PermKey
		if _, err := dao.OrderPerm.Ctx(ctx).Data(data).Insert(); err != nil {
			return err
		}
	}
	invalidatePermCache()
	return nil
}