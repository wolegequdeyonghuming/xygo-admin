// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package app

import (
	"context"

	"xygo/api/app"
	"xygo/internal/service"
)

type ControllerV1 struct{}

func NewV1() *ControllerV1 {
	return &ControllerV1{}
}

// AppVersionLatest 检查更新
func (c *ControllerV1) AppVersionLatest(ctx context.Context, req *appapi.AppVersionLatestReq) (res *appapi.AppVersionLatestRes, err error) {
	data, err := service.App().Latest(ctx, req.CurrentCode)
	if err != nil {
		return nil, err
	}
	return &appapi.AppVersionLatestRes{AppVersionLatestModel: *data}, nil
}
