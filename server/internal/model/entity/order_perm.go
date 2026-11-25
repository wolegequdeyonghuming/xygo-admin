// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderPerm is the golang structure for table order_perm.
type OrderPerm struct {
	Id         int64  `json:"id"         orm:"id"          description:""`                                                                                                           //
	RoleKey    string `json:"roleKey"    orm:"role_key"    description:""`                                                                                                           //
	PermKey    string `json:"permKey"    orm:"perm_key"    description:"record/dispatch/appoint/visit/handle/reopen/archiveChange/delete/export/commentAdd/commentDelete/adminEdit"` // record/dispatch/appoint/visit/handle/reopen/archiveChange/delete/export/commentAdd/commentDelete/adminEdit
	CanOperate int    `json:"canOperate" orm:"can_operate" description:""`                                                                                                           //
	UpdatedBy  int64  `json:"updatedBy"  orm:"updated_by"  description:""`                                                                                                           //
	UpdatedAt  int64  `json:"updatedAt"  orm:"updated_at"  description:""`                                                                                                           //
}
