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

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"

	"xygo/internal/consts"
	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
)

// ScopeRule 角色数据范围规则
type ScopeRule struct {
	ScopeType   string
	Statuses    []int
}

// PermConfig 订单权限配置快照，每次请求按需从库里读取，不做缓存
type PermConfig struct {
	Perms  map[string]map[string]bool // roleKey -> permKey -> 是否允许
	Scopes map[string]ScopeRule       // roleKey -> 数据范围
}

// IsAdminRole 是否为不受配置限制的角色
func IsAdminRole(role string) bool {
	return role == consts.RoleAdmin || consts.IsSuperRole(role)
}

// LoadPermConfig 读取权限与数据范围配置
func LoadPermConfig(ctx context.Context) (*PermConfig, error) {
	cfg := &PermConfig{
		Perms:  make(map[string]map[string]bool),
		Scopes: make(map[string]ScopeRule),
	}

	var perms []struct {
		RoleKey    string `json:"role_key"`
		PermKey    string `json:"perm_key"`
		CanOperate int    `json:"can_operate"`
	}
	if err := dao.OrderPerm.Ctx(ctx).Fields("role_key,perm_key,can_operate").Scan(&perms); err != nil {
		return nil, err
	}
	for _, p := range perms {
		if cfg.Perms[p.RoleKey] == nil {
			cfg.Perms[p.RoleKey] = make(map[string]bool)
		}
		cfg.Perms[p.RoleKey][p.PermKey] = p.CanOperate == 1
	}

	var scopes []struct {
		RoleKey      string `json:"role_key"`
		ScopeType    string `json:"scope_type"`
		StatusFilter string `json:"status_filter"`
	}
	if err := dao.OrderScope.Ctx(ctx).Fields("role_key,scope_type,status_filter").Scan(&scopes); err != nil {
		return nil, err
	}
	for _, s := range scopes {
		cfg.Scopes[s.RoleKey] = ScopeRule{
			ScopeType: s.ScopeType,
			Statuses:  ParseStatusFilter(s.StatusFilter),
		}
	}
	return cfg, nil
}

// ParseStatusFilter 解析逗号分隔的状态串
func ParseStatusFilter(raw string) []int {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return nil
	}
	result := make([]int, 0, 8)
	for _, part := range strings.Split(raw, ",") {
		v, err := strconv.Atoi(strings.TrimSpace(part))
		if err == nil {
			result = append(result, v)
		}
	}
	return result
}

// CanDo 判断角色是否具备某项权限，管理员与超管不受配置限制
func (c *PermConfig) CanDo(role string, perm string) bool {
	if IsAdminRole(role) {
		return true
	}
	if c == nil {
		return false
	}
	return c.Perms[role][perm]
}

// ScopeOf 取角色数据范围，管理员与超管恒为全部
func (c *PermConfig) ScopeOf(role string) ScopeRule {
	if IsAdminRole(role) {
		return ScopeRule{ScopeType: of.ScopeAll}
	}
	if c != nil {
		if rule, ok := c.Scopes[role]; ok {
			return rule
		}
	}
	// 未配置的角色默认看不到任何订单
	return ScopeRule{ScopeType: "none"}
}

// ApplyScope 按角色数据范围给查询加上过滤条件
func (c *PermConfig) ApplyScope(model *gdb.Model, role string, userId int64) *gdb.Model {
	rule := c.ScopeOf(role)
	if len(rule.Statuses) > 0 {
		model = model.WhereIn("t.order_status", rule.Statuses)
	}
	switch rule.ScopeType {
	case of.ScopeAll:
		return model
	case of.ScopeOwnRecord:
		return model.Where("t.telemarketer_id", userId)
	case of.ScopeOwnAgent:
		return model.Where("t.agent_id", userId)
	case of.ScopeOwnRelated:
		return model.Where("(t.telemarketer_id = ? OR t.agent_id = ?)", userId, userId)
	default:
		return model.Where("1 = 0")
	}
}

// MatchScope 判断订单归属是否落在角色数据范围内，用于详情与流水等子资源校验
func (c *PermConfig) MatchScope(role string, userId int64, status int, telemarketerId int64, agentId int64) bool {
	rule := c.ScopeOf(role)
	if len(rule.Statuses) > 0 {
		found := false
		for _, s := range rule.Statuses {
			if s == status {
				found = true
				break
			}
		}
		if !found {
			return false
		}
	}
	switch rule.ScopeType {
	case of.ScopeAll:
		return true
	case of.ScopeOwnRecord:
		return telemarketerId == userId
	case of.ScopeOwnAgent:
		return agentId == userId
	case of.ScopeOwnRelated:
		return telemarketerId == userId || agentId == userId
	}
	return false
}

// MyPerms 返回当前用户的权限开关，供前端顶部按钮使用
func (c *PermConfig) MyPerms(role string) map[string]bool {
	keys := []string{
		of.PermRecord, of.PermDispatch, of.PermAppoint, of.PermVisit, of.PermHandle,
		of.PermReopen, of.PermArchiveChange, of.PermDelete, of.PermExport,
		of.PermCommentAdd, of.PermCommentDelete, of.PermAdminEdit,
	}
	result := make(map[string]bool, len(keys))
	for _, k := range keys {
		result[k] = c.CanDo(role, k)
	}
	result["isAdmin"] = IsAdminRole(role)
	return result
}

func logPermWarn(ctx context.Context, msg string) {
	g.Log().Warning(ctx, msg)
}
