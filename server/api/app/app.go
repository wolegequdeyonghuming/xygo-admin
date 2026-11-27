// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package appapi

import (
	"github.com/gogf/gf/v2/frame/g"

	in "xygo/internal/model/input/appin"
)

// AppVersionLatestReq 检查更新
type AppVersionLatestReq struct {
	g.Meta `path:"/admin/app/version/latest" method:"get" tags:"App" summary:"检查更新"`
	in.AppVersionLatestInp
}

// AppVersionLatestRes 检查更新出参
type AppVersionLatestRes struct {
	in.AppVersionLatestModel
}
