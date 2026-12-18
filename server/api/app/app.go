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

// ==================== 版本管理 ====================

// AppVersionListReq 版本列表
type AppVersionListReq struct {
	g.Meta `path:"/admin/app/version/list" method:"get" tags:"App" summary:"版本列表"`
	in.AppVersionListInp
}

// AppVersionListRes 版本列表出参
type AppVersionListRes struct {
	in.AppVersionListModel
}

// AppVersionSaveReq 保存版本
type AppVersionSaveReq struct {
	g.Meta `path:"/admin/app/version/save" method:"post" tags:"App" summary:"保存版本"`
	in.AppVersionSaveInp
}

// AppVersionSaveRes 保存版本出参
type AppVersionSaveRes struct {
	in.AppVersionSaveModel
}

// AppVersionDeleteReq 删除版本
type AppVersionDeleteReq struct {
	g.Meta `path:"/admin/app/version/delete" method:"post" tags:"App" summary:"删除版本"`
	in.AppVersionIdInp
}

// AppVersionDeleteRes 删除版本出参
type AppVersionDeleteRes struct{}

// AppVersionSetCurrentReq 设为当前版本
type AppVersionSetCurrentReq struct {
	g.Meta `path:"/admin/app/version/setCurrent" method:"post" tags:"App" summary:"设为当前版本"`
	in.AppVersionIdInp
}

// AppVersionSetCurrentRes 设为当前版本出参
type AppVersionSetCurrentRes struct{}

// AppVersionUploadReq 上传 APK
type AppVersionUploadReq struct {
	g.Meta `path:"/admin/app/version/upload" method:"post" mime:"multipart/form-data" tags:"App" summary:"上传 APK"`
}

// AppVersionUploadRes 上传 APK 出参
type AppVersionUploadRes struct {
	in.AppVersionUploadModel
}

// AppVersionGetLatestReq 下载最新 APK（公开，登录页二维码指向这里）
type AppVersionGetLatestReq struct {
	g.Meta `path:"/app/version/getLatest" method:"get" tags:"App" summary:"下载最新 APK"`
}

// AppVersionGetLatestRes 下载最新 APK 出参
type AppVersionGetLatestRes struct{}

// AppVersionGetLatestAdminReq 下载最新 APK（后台路径，鉴权白名单放行）
type AppVersionGetLatestAdminReq struct {
	g.Meta `path:"/admin/app/version/getLatest" method:"get" tags:"App" summary:"下载最新 APK"`
}

// AppVersionGetLatestAdminRes 下载最新 APK 出参
type AppVersionGetLatestAdminRes struct{}
