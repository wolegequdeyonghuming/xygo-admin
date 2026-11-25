// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package service

import (
	"context"

	in "xygo/internal/model/input/orderin"
)

// IOrder 订单服务
type IOrder interface {
	// 动作
	RecordSave(ctx context.Context, req *in.RecordSaveInp) (int64, error)
	Dispatch(ctx context.Context, req *in.DispatchInp) error
	Reassign(ctx context.Context, req *in.ReassignInp) error
	Appoint(ctx context.Context, req *in.AppointInp) error
	Visit(ctx context.Context, req *in.VisitInp) error
	Handle(ctx context.Context, req *in.HandleInp) error
	Reopen(ctx context.Context, req *in.SimpleIdInp) error
	ArchiveChange(ctx context.Context, req *in.ArchiveChangeInp) error
	AdminSave(ctx context.Context, req *in.AdminSaveInp) error
	Delete(ctx context.Context, req *in.SimpleIdInp) error
}

var orderService IOrder

// Order 取订单服务
func Order() IOrder {
	if orderService == nil {
		panic("implement not found for interface IOrder, forgot register?")
	}
	return orderService
}

// RegisterOrder 注册订单服务实现
func RegisterOrder(i IOrder) {
	orderService = i
}
