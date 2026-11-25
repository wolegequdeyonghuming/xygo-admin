// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderFlow is the golang structure for table order_flow.
type OrderFlow struct {
	Id           int64  `json:"id"           orm:"id"             description:""`                                                                                                                                                              //
	OrderId      int64  `json:"orderId"      orm:"order_id"       description:""`                                                                                                                                                              //
	Action       string `json:"action"       orm:"action"         description:"record.create/record.update/dispatch/reassign/appoint/visit/visit.update/handle.close/handle.follow/handle.reschedule/reopen/archive.change/delete/admin.edit"` // record.create/record.update/dispatch/reassign/appoint/visit/visit.update/handle.close/handle.follow/handle.reschedule/reopen/archive.change/delete/admin.edit
	FromStatus   int    `json:"fromStatus"   orm:"from_status"    description:""`                                                                                                                                                              //
	ToStatus     int    `json:"toStatus"     orm:"to_status"      description:""`                                                                                                                                                              //
	OperatorId   int64  `json:"operatorId"   orm:"operator_id"    description:""`                                                                                                                                                              //
	OperatorRole string `json:"operatorRole" orm:"operator_role"  description:""`                                                                                                                                                              //
	OperatorName string `json:"operatorName" orm:"operator_name"  description:""`                                                                                                                                                              //
	OwnerId      int64  `json:"ownerId"      orm:"owner_id"       description:""`                                                                                                                                                              //
	TargetUserId int64  `json:"targetUserId" orm:"target_user_id" description:""`                                                                                                                                                              //
	Remark       string `json:"remark"       orm:"remark"         description:""`                                                                                                                                                              //
	Payload      string `json:"payload"      orm:"payload"        description:"本次提交字段 JSON"`                                                                                                                                                   // 本次提交字段 JSON
	CreatedAt    int64  `json:"createdAt"    orm:"created_at"     description:""`                                                                                                                                                              //
}
