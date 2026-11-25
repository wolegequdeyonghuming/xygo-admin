// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package order

import (
	"github.com/gogf/gf/v2/frame/g"

	in "xygo/internal/model/input/orderin"
)

// RecordSaveReq 录单保存
type RecordSaveReq struct {
	g.Meta `path:"/admin/order/record/save" method:"post" tags:"Order" summary:"录单保存"`
	in.RecordSaveInp
}

// RecordSaveRes 录单保存出参
type RecordSaveRes struct {
	Id int64 `json:"id,string" dc:"订单ID"`
}

// DispatchReq 派单
type DispatchReq struct {
	g.Meta `path:"/admin/order/dispatch" method:"post" tags:"Order" summary:"派单"`
	in.DispatchInp
}

// DispatchRes 派单出参
type DispatchRes struct{}

// ReassignReq 改派
type ReassignReq struct {
	g.Meta `path:"/admin/order/reassign" method:"post" tags:"Order" summary:"改派"`
	in.ReassignInp
}

// ReassignRes 改派出参
type ReassignRes struct{}

// AppointReq 预约
type AppointReq struct {
	g.Meta `path:"/admin/order/appoint" method:"post" tags:"Order" summary:"预约"`
	in.AppointInp
}

// AppointRes 预约出参
type AppointRes struct{}

// VisitReq 上门
type VisitReq struct {
	g.Meta `path:"/admin/order/visit" method:"post" tags:"Order" summary:"上门"`
	in.VisitInp
}

// VisitRes 上门出参
type VisitRes struct{}

// HandleReq 话务处理
type HandleReq struct {
	g.Meta `path:"/admin/order/handle" method:"post" tags:"Order" summary:"话务处理"`
	in.HandleInp
}

// HandleRes 话务处理出参
type HandleRes struct{}

// ReopenReq 激活
type ReopenReq struct {
	g.Meta `path:"/admin/order/reopen" method:"post" tags:"Order" summary:"激活"`
	in.SimpleIdInp
}

// ReopenRes 激活出参
type ReopenRes struct{}

// ArchiveChangeReq 状态互转
type ArchiveChangeReq struct {
	g.Meta `path:"/admin/order/archive/change" method:"post" tags:"Order" summary:"待跟进与未成交互转"`
	in.ArchiveChangeInp
}

// ArchiveChangeRes 状态互转出参
type ArchiveChangeRes struct{}

// AdminSaveReq 修改订单
type AdminSaveReq struct {
	g.Meta `path:"/admin/order/admin/save" method:"post" tags:"Order" summary:"修改订单"`
	in.AdminSaveInp
}

// AdminSaveRes 修改订单出参
type AdminSaveRes struct{}

// DeleteReq 删除订单
type DeleteReq struct {
	g.Meta `path:"/admin/order/delete" method:"post" tags:"Order" summary:"删除订单"`
	in.SimpleIdInp
}

// DeleteRes 删除订单出参
type DeleteRes struct{}
