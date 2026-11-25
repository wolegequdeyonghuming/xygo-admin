// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

// OrderComment is the golang structure for table order_comment.
type OrderComment struct {
	Id        int64  `json:"id"        orm:"id"         description:""` //
	OrderId   int64  `json:"orderId"   orm:"order_id"   description:""` //
	Step      string `json:"step"      orm:"step"       description:""` //
	UserId    int64  `json:"userId"    orm:"user_id"    description:""` //
	Content   string `json:"content"   orm:"content"    description:""` //
	IsDeleted int    `json:"isDeleted" orm:"is_deleted" description:""` //
	CreatedAt int64  `json:"createdAt" orm:"created_at" description:""` //
	UpdatedAt int64  `json:"updatedAt" orm:"updated_at" description:""` //
}
