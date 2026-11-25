// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
)

// OrderExportTemplate is the golang structure of table xy_order_export_template for DAO operations like Where/Data.
type OrderExportTemplate struct {
	g.Meta       `orm:"table:xy_order_export_template, do:true"`
	Id           any //
	Name         any //
	AttachmentId any //
	ColumnMap    any // 表头到字段映射 JSON
	IsEnabled    any //
	Remark       any //
	CreatedBy    any //
	CreatedAt    any //
	UpdatedBy    any //
	UpdatedAt    any //
	IsDeleted    any //
}
