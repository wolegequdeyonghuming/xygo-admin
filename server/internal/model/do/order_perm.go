// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderPerm is the golang structure of table xy_order_perm for DAO operations like Where/Data.
type OrderPerm struct {
	g.Meta     `orm:"table:xy_order_perm, do:true"`
	Id         any //
	RoleKey    any //
	PermKey    any // record/dispatch/appoint/visit/handle/reopen/archiveChange/delete/export/commentAdd/commentDelete/adminEdit
	CanOperate any //
	UpdatedBy  any //
	UpdatedAt  any //
}
