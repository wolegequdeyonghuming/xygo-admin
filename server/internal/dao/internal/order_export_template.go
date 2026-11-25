// ==========================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// ==========================================================================

package internal

import (
	"context"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"
)

// OrderExportTemplateDao is the data access object for the table xy_order_export_template.
type OrderExportTemplateDao struct {
	table    string                     // table is the underlying table name of the DAO.
	group    string                     // group is the database configuration group name of the current DAO.
	columns  OrderExportTemplateColumns // columns contains all the column names of Table for convenient usage.
	handlers []gdb.ModelHandler         // handlers for customized model modification.
}

// OrderExportTemplateColumns defines and stores column names for the table xy_order_export_template.
type OrderExportTemplateColumns struct {
	Id           string //
	Name         string //
	AttachmentId string //
	ColumnMap    string // 表头到字段映射 JSON
	IsEnabled    string //
	Remark       string //
	CreatedBy    string //
	CreatedAt    string //
	UpdatedBy    string //
	UpdatedAt    string //
	IsDeleted    string //
}

// orderExportTemplateColumns holds the columns for the table xy_order_export_template.
var orderExportTemplateColumns = OrderExportTemplateColumns{
	Id:           "id",
	Name:         "name",
	AttachmentId: "attachment_id",
	ColumnMap:    "column_map",
	IsEnabled:    "is_enabled",
	Remark:       "remark",
	CreatedBy:    "created_by",
	CreatedAt:    "created_at",
	UpdatedBy:    "updated_by",
	UpdatedAt:    "updated_at",
	IsDeleted:    "is_deleted",
}

// NewOrderExportTemplateDao creates and returns a new DAO object for table data access.
func NewOrderExportTemplateDao(handlers ...gdb.ModelHandler) *OrderExportTemplateDao {
	return &OrderExportTemplateDao{
		group:    "default",
		table:    "xy_order_export_template",
		columns:  orderExportTemplateColumns,
		handlers: handlers,
	}
}

// DB retrieves and returns the underlying raw database management object of the current DAO.
func (dao *OrderExportTemplateDao) DB() gdb.DB {
	return g.DB(dao.group)
}

// Table returns the table name of the current DAO.
func (dao *OrderExportTemplateDao) Table() string {
	return dao.table
}

// Columns returns all column names of the current DAO.
func (dao *OrderExportTemplateDao) Columns() OrderExportTemplateColumns {
	return dao.columns
}

// Group returns the database configuration group name of the current DAO.
func (dao *OrderExportTemplateDao) Group() string {
	return dao.group
}

// Ctx creates and returns a Model for the current DAO. It automatically sets the context for the current operation.
func (dao *OrderExportTemplateDao) Ctx(ctx context.Context) *gdb.Model {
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
func (dao *OrderExportTemplateDao) Transaction(ctx context.Context, f func(ctx context.Context, tx gdb.TX) error) (err error) {
	return dao.Ctx(ctx).Transaction(ctx, f)
}
