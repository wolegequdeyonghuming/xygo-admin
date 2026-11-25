// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderScope is the golang structure of table xy_order_scope for DAO operations like Where/Data.
type OrderScope struct {
	g.Meta       `orm:"table:xy_order_scope, do:true"`
	Id           any //
	RoleKey      any //
	ScopeType    any // all / own_record / own_agent / own_related
	StatusFilter any //
	UpdatedBy    any //
	UpdatedAt    any //
}
