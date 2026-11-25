// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderComment is the golang structure of table xy_order_comment for DAO operations like Where/Data.
type OrderComment struct {
	g.Meta    `orm:"table:xy_order_comment, do:true"`
	Id        any //
	OrderId   any //
	Step      any //
	UserId    any //
	Content   any //
	IsDeleted any //
	CreatedAt any //
	UpdatedAt any //
}
