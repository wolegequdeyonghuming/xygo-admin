// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderExportTemplate is the golang structure for table order_export_template.
type OrderExportTemplate struct {
	Id           int64  `json:"id"           orm:"id"            description:""`             //
	Name         string `json:"name"         orm:"name"          description:""`             //
	AttachmentId int64  `json:"attachmentId" orm:"attachment_id" description:""`             //
	ColumnMap    string `json:"columnMap"    orm:"column_map"    description:"表头到字段映射 JSON"` // 表头到字段映射 JSON
	IsEnabled    int    `json:"isEnabled"    orm:"is_enabled"    description:""`             //
	Remark       string `json:"remark"       orm:"remark"        description:""`             //
	CreatedBy    int64  `json:"createdBy"    orm:"created_by"    description:""`             //
	CreatedAt    int64  `json:"createdAt"    orm:"created_at"    description:""`             //
	UpdatedBy    int64  `json:"updatedBy"    orm:"updated_by"    description:""`             //
	UpdatedAt    int64  `json:"updatedAt"    orm:"updated_at"    description:""`             //
	IsDeleted    int    `json:"isDeleted"    orm:"is_deleted"    description:""`             //
}
