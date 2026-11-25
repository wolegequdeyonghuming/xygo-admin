// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderNotifyRule is the golang structure for table order_notify_rule.
type OrderNotifyRule struct {
	Id              int64  `json:"id"              orm:"id"               description:""`                             //
	Action          string `json:"action"          orm:"action"           description:""`                             //
	Enabled         int    `json:"enabled"         orm:"enabled"          description:""`                             //
	ReceiverJson    string `json:"receiverJson"    orm:"receiver_json"    description:"通知对象 JSON 数组，元素 {type,value}"` // 通知对象 JSON 数组，元素 {type,value}
	TitleTemplate   string `json:"titleTemplate"   orm:"title_template"   description:""`                             //
	ContentTemplate string `json:"contentTemplate" orm:"content_template" description:""`                             //
	Remark          string `json:"remark"          orm:"remark"           description:""`                             //
	UpdatedBy       int64  `json:"updatedBy"       orm:"updated_by"       description:""`                             //
	UpdatedAt       int64  `json:"updatedAt"       orm:"updated_at"       description:""`                             //
}
