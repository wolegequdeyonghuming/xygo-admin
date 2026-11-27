// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// AppVersion is the golang structure for table app_version.
type AppVersion struct {
	Id          int64  `json:"id"          orm:"id"           description:""`            //
	VersionName string `json:"versionName" orm:"version_name" description:"版本名，如 1.0.1"` // 版本名，如 1.0.1
	VersionCode int    `json:"versionCode" orm:"version_code" description:"版本号，自增比较用"`   // 版本号，自增比较用
	FilePath    string `json:"filePath"    orm:"file_path"    description:"APK 文件地址"`    // APK 文件地址
	FileSize    int64  `json:"fileSize"    orm:"file_size"    description:"文件大小字节"`      // 文件大小字节
	Changelog   string `json:"changelog"   orm:"changelog"    description:"更新说明"`        // 更新说明
	ForceUpdate int    `json:"forceUpdate" orm:"force_update" description:"是否强制更新"`      // 是否强制更新
	IsCurrent   int    `json:"isCurrent"   orm:"is_current"   description:"是否当前版本"`      // 是否当前版本
	CreatedBy   int64  `json:"createdBy"   orm:"created_by"   description:""`            //
	CreatedAt   int    `json:"createdAt"   orm:"created_at"   description:""`            //
	UpdatedAt   int    `json:"updatedAt"   orm:"updated_at"   description:""`            //
}
