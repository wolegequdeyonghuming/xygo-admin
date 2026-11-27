// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// AppVersion is the golang structure of table xy_app_version for DAO operations like Where/Data.
type AppVersion struct {
	g.Meta      `orm:"table:xy_app_version, do:true"`
	Id          any //
	VersionName any // 版本名，如 1.0.1
	VersionCode any // 版本号，自增比较用
	FilePath    any // APK 文件地址
	FileSize    any // 文件大小字节
	Changelog   any // 更新说明
	ForceUpdate any // 是否强制更新
	IsCurrent   any // 是否当前版本
	CreatedBy   any //
	CreatedAt   any //
	UpdatedAt   any //
}
