// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderNotifyRule is the golang structure of table xy_order_notify_rule for DAO operations like Where/Data.
type OrderNotifyRule struct {
	g.Meta          `orm:"table:xy_order_notify_rule, do:true"`
	Id              any //
	Action          any //
	Enabled         any //
	ReceiverJson    any // 通知对象 JSON 数组，元素 {type,value}
	TitleTemplate   any //
	ContentTemplate any //
	Remark          any //
	UpdatedBy       any //
	UpdatedAt       any //
}
