// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package appin

// AppVersionLatestInp 最新版本入参
type AppVersionLatestInp struct {
	CurrentCode int `json:"currentCode" v:"required#当前版本号不能为空" dc:"当前版本号"`
}

// AppVersionItem 版本项
type AppVersionItem struct {
	Id          int64  `json:"id,string" dc:"ID"`
	VersionName string `json:"versionName" dc:"版本名"`
	VersionCode int    `json:"versionCode" dc:"版本号"`
	FilePath    string `json:"filePath" dc:"文件地址"`
	FileSize    int64  `json:"fileSize" dc:"文件大小"`
	Changelog   string `json:"changelog" dc:"更新说明"`
	ForceUpdate bool   `json:"forceUpdate" dc:"是否强制"`
}

// AppVersionLatestModel 最新版本出参
type AppVersionLatestModel struct {
	HasUpdate bool             `json:"hasUpdate" dc:"是否有更新"`
	Version   *AppVersionItem  `json:"version" dc:"最新版本，无更新为 null"`
}
