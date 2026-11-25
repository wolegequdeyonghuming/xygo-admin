// ==========================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// ==========================================================================

package internal

import (
	"context"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"
)

// OrderNotifyRuleDao is the data access object for the table xy_order_notify_rule.
type OrderNotifyRuleDao struct {
	table    string                 // table is the underlying table name of the DAO.
	group    string                 // group is the database configuration group name of the current DAO.
	columns  OrderNotifyRuleColumns // columns contains all the column names of Table for convenient usage.
	handlers []gdb.ModelHandler     // handlers for customized model modification.
}

// OrderNotifyRuleColumns defines and stores column names for the table xy_order_notify_rule.
type OrderNotifyRuleColumns struct {
	Id              string //
	Action          string //
	Enabled         string //
	ReceiverJson    string // 通知对象 JSON 数组，元素 {type,value}
	TitleTemplate   string //
	ContentTemplate string //
	Remark          string //
	UpdatedBy       string //
	UpdatedAt       string //
}

// orderNotifyRuleColumns holds the columns for the table xy_order_notify_rule.
var orderNotifyRuleColumns = OrderNotifyRuleColumns{
	Id:              "id",
	Action:          "action",
	Enabled:         "enabled",
	ReceiverJson:    "receiver_json",
	TitleTemplate:   "title_template",
	ContentTemplate: "content_template",
	Remark:          "remark",
	UpdatedBy:       "updated_by",
	UpdatedAt:       "updated_at",
}

// NewOrderNotifyRuleDao creates and returns a new DAO object for table data access.
func NewOrderNotifyRuleDao(handlers ...gdb.ModelHandler) *OrderNotifyRuleDao {
	return &OrderNotifyRuleDao{
		group:    "default",
		table:    "xy_order_notify_rule",
		columns:  orderNotifyRuleColumns,
		handlers: handlers,
	}
}

// DB retrieves and returns the underlying raw database management object of the current DAO.
func (dao *OrderNotifyRuleDao) DB() gdb.DB {
	return g.DB(dao.group)
}

// Table returns the table name of the current DAO.
func (dao *OrderNotifyRuleDao) Table() string {
	return dao.table
}

// Columns returns all column names of the current DAO.
func (dao *OrderNotifyRuleDao) Columns() OrderNotifyRuleColumns {
	return dao.columns
}

// Group returns the database configuration group name of the current DAO.
func (dao *OrderNotifyRuleDao) Group() string {
	return dao.group
}

// Ctx creates and returns a Model for the current DAO. It automatically sets the context for the current operation.
func (dao *OrderNotifyRuleDao) Ctx(ctx context.Context) *gdb.Model {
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
func (dao *OrderNotifyRuleDao) Transaction(ctx context.Context, f func(ctx context.Context, tx gdb.TX) error) (err error) {
	return dao.Ctx(ctx).Transaction(ctx, f)
}
