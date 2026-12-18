// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package service

import (
	"context"

	in "xygo/internal/model/input/appin"
)

// IApp APP 版本服务
type IApp interface {
	Latest(ctx context.Context, currentCode int) (*in.AppVersionLatestModel, error)
	// 版本管理
	List(ctx context.Context, inp *in.AppVersionListInp) (*in.AppVersionListModel, error)
	Save(ctx context.Context, inp *in.AppVersionSaveInp) (*in.AppVersionSaveModel, error)
	Delete(ctx context.Context, id int64) error
	SetCurrent(ctx context.Context, id int64) error
	// Current 当前最新版本（供下载使用）
	Current(ctx context.Context) (*in.AppVersionItem, error)
}

var localApp IApp

// App 获取 APP 服务
func App() IApp {
	if localApp == nil {
		panic("implement not found for IApp, forgot register?")
	}
	return localApp
}

// RegisterApp 注册 APP 服务
func RegisterApp(i IApp) {
	localApp = i
}
