// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderScope is the golang structure for table order_scope.
type OrderScope struct {
	Id           int64  `json:"id"           orm:"id"            description:""`                                           //
	RoleKey      string `json:"roleKey"      orm:"role_key"      description:""`                                           //
	ScopeType    string `json:"scopeType"    orm:"scope_type"    description:"all / own_record / own_agent / own_related"` // all / own_record / own_agent / own_related
	StatusFilter string `json:"statusFilter" orm:"status_filter" description:""`                                           //
	UpdatedBy    int64  `json:"updatedBy"    orm:"updated_by"    description:""`                                           //
	UpdatedAt    int64  `json:"updatedAt"    orm:"updated_at"    description:""`                                           //
}
