// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package applogic

import (
	"context"

	"xygo/internal/dao"
	"xygo/internal/model/entity"
	"xygo/internal/service"
	in "xygo/internal/model/input/appin"
)

type sApp struct{}

func init() {
	service.RegisterApp(New())
}

func New() *sApp {
	return &sApp{}
}

// Latest 检查最新版本
func (s *sApp) Latest(ctx context.Context, currentCode int) (*in.AppVersionLatestModel, error) {
	var version entity.AppVersion
	err := dao.AppVersion.Ctx(ctx).Where("is_current", 1).Scan(&version)
	if err != nil || version.Id == 0 {
		return &in.AppVersionLatestModel{HasUpdate: false}, nil
	}
	if version.VersionCode <= currentCode {
		return &in.AppVersionLatestModel{HasUpdate: false}, nil
	}
	return &in.AppVersionLatestModel{
		HasUpdate: true,
		Version: &in.AppVersionItem{
			Id:          version.Id,
			VersionName: version.VersionName,
			VersionCode: version.VersionCode,
			FilePath:    version.FilePath,
			FileSize:    version.FileSize,
			Changelog:   version.Changelog,
			ForceUpdate: version.ForceUpdate == 1,
		},
	}, nil
}