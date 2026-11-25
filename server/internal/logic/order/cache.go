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
)

// 只缓存权限配置，其余数据每次直接查库
type orderCache struct {
	mu         sync.RWMutex
	permCfg    *PermConfig
	permExpire time.Time
}

var orderMem = &orderCache{}

// 权限配置缓存时长
const permCacheTTL = 5 * time.Second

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
