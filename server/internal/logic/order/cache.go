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
	"sync"
	"time"

	"xygo/internal/dao"
	"xygo/internal/service"
)

// 订单模块进程内缓存，单实例部署，读写都在本进程
type orderCache struct {
	mu            sync.RWMutex
	permCfg       *PermConfig
	permExpire    time.Time
	userNames     map[int64]string
	userExpire    time.Time
	areaLabels    map[string]string
	areaExpire    time.Time
	dispatcherIDs []int64
	dispatcherExp time.Time
}

var orderMem = &orderCache{}

// 缓存时长
const (
	permCacheTTL = 5 * time.Second
	userCacheTTL = 60 * time.Second
	areaCacheTTL = 300 * time.Second
)

// cachedPermConfig 读取权限配置，短缓存
func cachedPermConfig(ctx context.Context) (*PermConfig, error) {
	orderMem.mu.RLock()
	cfg := orderMem.permCfg
	expire := orderMem.permExpire
	orderMem.mu.RUnlock()
	if cfg != nil && time.Now().Before(expire) {
		return cfg, nil
	}
	fresh, err := LoadPermConfig(ctx)
	if err != nil {
		return nil, err
	}
	orderMem.mu.Lock()
	orderMem.permCfg = fresh
	orderMem.permExpire = time.Now().Add(permCacheTTL)
	orderMem.mu.Unlock()
	return fresh, nil
}

// invalidatePermCache 配置变更后立即失效
func invalidatePermCache() {
	orderMem.mu.Lock()
	orderMem.permCfg = nil
	orderMem.permExpire = time.Time{}
	orderMem.mu.Unlock()
}

// cachedUserNames 用户 ID 到姓名
func cachedUserNames(ctx context.Context) (map[int64]string, error) {
	orderMem.mu.RLock()
	names := orderMem.userNames
	expire := orderMem.userExpire
	orderMem.mu.RUnlock()
	if names != nil && time.Now().Before(expire) {
		return names, nil
	}
	var rows []struct {
		Id       int64  `json:"id"`
		Name     string `json:"name"`
		RealName string `json:"real_name"`
		Nickname string `json:"nickname"`
		Username string `json:"username"`
	}
	err := dao.AdminUser.Ctx(ctx).Fields("id,real_name,nickname,username").Scan(&rows)
	if err != nil {
		return nil, err
	}
	fresh := make(map[int64]string, len(rows))
	for _, r := range rows {
		name := r.RealName
		if name == "" {
			name = r.Nickname
		}
		if name == "" {
			name = r.Username
		}
		fresh[r.Id] = name
	}
	orderMem.mu.Lock()
	orderMem.userNames = fresh
	orderMem.userExpire = time.Now().Add(userCacheTTL)
	orderMem.mu.Unlock()
	return fresh, nil
}

// invalidateUserCache 用户变更后调用
func invalidateUserCache() {
	orderMem.mu.Lock()
	orderMem.userNames = nil
	orderMem.userExpire = time.Time{}
	orderMem.dispatcherIDs = nil
	orderMem.dispatcherExp = time.Time{}
	orderMem.mu.Unlock()
}

// cachedAreaLabels 区县字典
func cachedAreaLabels(ctx context.Context) map[string]string {
	orderMem.mu.RLock()
	labels := orderMem.areaLabels
	expire := orderMem.areaExpire
	orderMem.mu.RUnlock()
	if labels != nil && time.Now().Before(expire) {
		return labels
	}
	fresh := make(map[string]string)
	if items, err := service.Dict().GetByType(ctx, "area"); err == nil {
		for _, item := range items {
			fresh[item.Value] = item.Label
		}
	}
	orderMem.mu.Lock()
	orderMem.areaLabels = fresh
	orderMem.areaExpire = time.Now().Add(areaCacheTTL)
	orderMem.mu.Unlock()
	return fresh
}

// cachedDispatcherIDs 派单员角色下的账号
func cachedDispatcherIDs(ctx context.Context) []int64 {
	orderMem.mu.RLock()
	ids := orderMem.dispatcherIDs
	expire := orderMem.dispatcherExp
	orderMem.mu.RUnlock()
	if ids != nil && time.Now().Before(expire) {
		return ids
	}
	fresh := roleUsers(ctx, "dispatcher")
	orderMem.mu.Lock()
	orderMem.dispatcherIDs = fresh
	orderMem.dispatcherExp = time.Now().Add(userCacheTTL)
	orderMem.mu.Unlock()
	return fresh
}

// dispatcherNamesText 派单员姓名，逗号分隔
func dispatcherNamesText(ctx context.Context) string {
	names, err := cachedUserNames(ctx)
	if err != nil {
		return "派单员"
	}
	ids := cachedDispatcherIDs(ctx)
	if len(ids) == 0 {
		return "派单员"
	}
	result := ""
	for i, id := range ids {
		name := names[id]
		if name == "" {
			continue
		}
		if i > 0 && result != "" {
			result += "、"
		}
		result += name
	}
	if result == "" {
		return "派单员"
	}
	return result
}
