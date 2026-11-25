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
	"crypto/md5"
	"encoding/hex"
	"strings"
	"sync"
	"time"

	"github.com/gogf/gf/v2/net/ghttp"
)

// 权限按登录令牌缓存，用户重新登录换新 token 自动取新权限
type permEntry struct {
	cfg    *PermConfig
	expire time.Time
}

var permCache = struct {
	mu   sync.RWMutex
	data map[string]permEntry
}{data: make(map[string]permEntry)}

// 缓存时长，按登录态算，配置变更会主动清空
const permCacheTTL = 30 * time.Minute

// cacheKeyFromToken 取当前请求的令牌摘要
func cacheKeyFromToken(ctx context.Context) string {
	r := ghttp.RequestFromCtx(ctx)
	if r == nil {
		return "anonymous"
	}
	auth := strings.TrimSpace(r.Header.Get("Authorization"))
	if auth == "" {
		return "anonymous"
	}
	sum := md5.Sum([]byte(auth))
	return hex.EncodeToString(sum[:])
}

// cachedPermConfig 读取权限配置，按令牌缓存
func cachedPermConfig(ctx context.Context) (*PermConfig, error) {
	key := cacheKeyFromToken(ctx)

	permCache.mu.RLock()
	entry, ok := permCache.data[key]
	permCache.mu.RUnlock()
	if ok && time.Now().Before(entry.expire) {
		return entry.cfg, nil
	}

	fresh, err := LoadPermConfig(ctx)
	if err != nil {
		return nil, err
	}
	permCache.mu.Lock()
	// 顺手清理过期条目，避免无限增长
	for k, v := range permCache.data {
		if time.Now().After(v.expire) {
			delete(permCache.data, k)
		}
	}
	permCache.data[key] = permEntry{cfg: fresh, expire: time.Now().Add(permCacheTTL)}
	permCache.mu.Unlock()
	return fresh, nil
}

// invalidatePermCache 配置变更后清空全部缓存
func invalidatePermCache() {
	permCache.mu.Lock()
	permCache.data = make(map[string]permEntry)
	permCache.mu.Unlock()
}
