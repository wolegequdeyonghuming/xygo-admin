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

	"xygo/internal/service"
)

type sOrder struct{}

func init() {
	service.RegisterOrder(New())
}

// New 构造订单服务
func New() *sOrder {
	return &sOrder{}
}

var _ = context.Background
