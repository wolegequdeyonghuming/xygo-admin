// ==========================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// ==========================================================================

package internal

import (
	"context"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"
)

// OrderFlowDao is the data access object for the table xy_order_flow.
type OrderFlowDao struct {
	table    string             // table is the underlying table name of the DAO.
	group    string             // group is the database configuration group name of the current DAO.
	columns  OrderFlowColumns   // columns contains all the column names of Table for convenient usage.
	handlers []gdb.ModelHandler // handlers for customized model modification.
}

// OrderFlowColumns defines and stores column names for the table xy_order_flow.
type OrderFlowColumns struct {
	Id           string //
	OrderId      string //
	Action       string // record.create/record.update/dispatch/reassign/appoint/visit/visit.update/handle.close/handle.follow/handle.reschedule/reopen/archive.change/delete/admin.edit
	FromStatus   string //
	ToStatus     string //
	OperatorId   string //
	OperatorRole string //
	OperatorName string //
	OwnerId      string //
	TargetUserId string //
	Remark       string //
	Payload      string // 本次提交字段 JSON
	CreatedAt    string //
}

// orderFlowColumns holds the columns for the table xy_order_flow.
var orderFlowColumns = OrderFlowColumns{
	Id:           "id",
	OrderId:      "order_id",
	Action:       "action",
	FromStatus:   "from_status",
	ToStatus:     "to_status",
	OperatorId:   "operator_id",
	OperatorRole: "operator_role",
	OperatorName: "operator_name",
	OwnerId:      "owner_id",
	TargetUserId: "target_user_id",
	Remark:       "remark",
	Payload:      "payload",
	CreatedAt:    "created_at",
}

// NewOrderFlowDao creates and returns a new DAO object for table data access.
func NewOrderFlowDao(handlers ...gdb.ModelHandler) *OrderFlowDao {
	return &OrderFlowDao{
		group:    "default",
		table:    "xy_order_flow",
		columns:  orderFlowColumns,
		handlers: handlers,
	}
}

// DB retrieves and returns the underlying raw database management object of the current DAO.
func (dao *OrderFlowDao) DB() gdb.DB {
	return g.DB(dao.group)
}

// Table returns the table name of the current DAO.
func (dao *OrderFlowDao) Table() string {
	return dao.table
}

// Columns returns all column names of the current DAO.
func (dao *OrderFlowDao) Columns() OrderFlowColumns {
	return dao.columns
}

// Group returns the database configuration group name of the current DAO.
func (dao *OrderFlowDao) Group() string {
	return dao.group
}

// Ctx creates and returns a Model for the current DAO. It automatically sets the context for the current operation.
func (dao *OrderFlowDao) Ctx(ctx context.Context) *gdb.Model {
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
func (dao *OrderFlowDao) Transaction(ctx context.Context, f func(ctx context.Context, tx gdb.TX) error) (err error) {
	return dao.Ctx(ctx).Transaction(ctx, f)
}
