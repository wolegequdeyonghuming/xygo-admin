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

// ==================== 版本管理 ====================

// AppVersionListInp 版本列表入参
type AppVersionListInp struct {
	Page     int `json:"page" d:"1" dc:"页码"`
	PageSize int `json:"pageSize" d:"20" dc:"每页条数"`
}

// AppVersionAdminItem 后台版本项
type AppVersionAdminItem struct {
	Id          int64  `json:"id,string" dc:"ID"`
	VersionName string `json:"versionName" dc:"版本名"`
	VersionCode int    `json:"versionCode" dc:"版本号"`
	FilePath    string `json:"filePath" dc:"文件地址"`
	FileSize    int64  `json:"fileSize" dc:"文件大小"`
	Changelog   string `json:"changelog" dc:"更新说明"`
	ForceUpdate bool   `json:"forceUpdate" dc:"是否强制更新"`
	IsCurrent   bool   `json:"isCurrent" dc:"是否当前版本"`
	CreatedAt   int    `json:"createdAt" dc:"创建时间"`
	UpdatedAt   int    `json:"updatedAt" dc:"更新时间"`
}

// AppVersionListModel 版本列表出参
type AppVersionListModel struct {
	List     []AppVersionAdminItem `json:"list" dc:"版本列表"`
	Total    int                   `json:"total" dc:"总数"`
	Page     int                   `json:"page" dc:"页码"`
	PageSize int                   `json:"pageSize" dc:"每页条数"`
}

// AppVersionSaveInp 保存版本入参
type AppVersionSaveInp struct {
	Id          int64  `json:"id" dc:"ID，空则新增"`
	VersionName string `json:"versionName" v:"required#版本名不能为空" dc:"版本名"`
	VersionCode int    `json:"versionCode" v:"required|min:1#版本号不能为空|版本号必须大于0" dc:"版本号"`
	FilePath    string `json:"filePath" v:"required#请先上传 APK 文件" dc:"文件地址"`
	FileSize    int64  `json:"fileSize" dc:"文件大小"`
	Changelog   string `json:"changelog" dc:"更新说明"`
	ForceUpdate bool   `json:"forceUpdate" dc:"是否强制更新"`
	IsCurrent   bool   `json:"isCurrent" dc:"是否当前版本"`
}

// AppVersionSaveModel 保存版本出参
type AppVersionSaveModel struct {
	Id int64 `json:"id,string" dc:"ID"`
}

// AppVersionIdInp 版本 ID 入参
type AppVersionIdInp struct {
	Id int64 `json:"id" v:"required#ID不能为空" dc:"ID"`
}

// AppVersionUploadModel 上传 APK 出参
type AppVersionUploadModel struct {
	URL  string `json:"url" dc:"可访问地址"`
	Path string `json:"path" dc:"存储路径"`
	Size int64  `json:"size" dc:"文件大小"`
}
