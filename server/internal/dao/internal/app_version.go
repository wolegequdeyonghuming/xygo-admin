// ==========================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// ==========================================================================

package internal

import (
	"context"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"
)

// AppVersionDao is the data access object for the table xy_app_version.
type AppVersionDao struct {
	table    string             // table is the underlying table name of the DAO.
	group    string             // group is the database configuration group name of the current DAO.
	columns  AppVersionColumns  // columns contains all the column names of Table for convenient usage.
	handlers []gdb.ModelHandler // handlers for customized model modification.
}

// AppVersionColumns defines and stores column names for the table xy_app_version.
type AppVersionColumns struct {
	Id          string //
	VersionName string // 版本名，如 1.0.1
	VersionCode string // 版本号，自增比较用
	FilePath    string // APK 文件地址
	FileSize    string // 文件大小字节
	Changelog   string // 更新说明
	ForceUpdate string // 是否强制更新
	IsCurrent   string // 是否当前版本
	CreatedBy   string //
	CreatedAt   string //
	UpdatedAt   string //
}

// appVersionColumns holds the columns for the table xy_app_version.
var appVersionColumns = AppVersionColumns{
	Id:          "id",
	VersionName: "version_name",
	VersionCode: "version_code",
	FilePath:    "file_path",
	FileSize:    "file_size",
	Changelog:   "changelog",
	ForceUpdate: "force_update",
	IsCurrent:   "is_current",
	CreatedBy:   "created_by",
	CreatedAt:   "created_at",
	UpdatedAt:   "updated_at",
}

// NewAppVersionDao creates and returns a new DAO object for table data access.
func NewAppVersionDao(handlers ...gdb.ModelHandler) *AppVersionDao {
	return &AppVersionDao{
		group:    "default",
		table:    "xy_app_version",
		columns:  appVersionColumns,
		handlers: handlers,
	}
}

// DB retrieves and returns the underlying raw database management object of the current DAO.
func (dao *AppVersionDao) DB() gdb.DB {
	return g.DB(dao.group)
}

// Table returns the table name of the current DAO.
func (dao *AppVersionDao) Table() string {
	return dao.table
}

// Columns returns all column names of the current DAO.
func (dao *AppVersionDao) Columns() AppVersionColumns {
	return dao.columns
}

// Group returns the database configuration group name of the current DAO.
func (dao *AppVersionDao) Group() string {
	return dao.group
}

// Ctx creates and returns a Model for the current DAO. It automatically sets the context for the current operation.
func (dao *AppVersionDao) Ctx(ctx context.Context) *gdb.Model {
	model := dao.DB().Model(dao.table)
	for _, handler := range dao.handlers {
		model = handler(model)
	}
	return model.Safe().Ctx(ctx)
}

// Transaction wraps the transaction logic using function f.
// It rolls back the transaction and returns the error if function f returns a non-nil error.
// It commits the transaction and returns nil if function f returns nil.
//
// Note: Do not commit or roll back the transaction in function f,
// as it is automatically handled by this function.
func (dao *AppVersionDao) Transaction(ctx context.Context, f func(ctx context.Context, tx gdb.TX) error) (err error) {
	return dao.Ctx(ctx).Transaction(ctx, f)
}
