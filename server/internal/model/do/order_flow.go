// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderFlow is the golang structure of table xy_order_flow for DAO operations like Where/Data.
type OrderFlow struct {
	g.Meta       `orm:"table:xy_order_flow, do:true"`
	Id           any //
	OrderId      any //
	Action       any // record.create/record.update/dispatch/reassign/appoint/visit/visit.update/handle.close/handle.follow/handle.reschedule/reopen/archive.change/delete/admin.edit
	FromStatus   any //
	ToStatus     any //
	OperatorId   any //
	OperatorRole any //
	OperatorName any //
	OwnerId      any //
	TargetUserId any //
	Remark       any //
	Payload      any // 本次提交字段 JSON
	CreatedAt    any //
}
