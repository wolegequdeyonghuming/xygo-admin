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
	"context"

	api "xygo/api/order"
	"xygo/internal/service"
)

// ControllerV1 订单控制器
type ControllerV1 struct{}

// NewV1 构造订单控制器
func NewV1() *ControllerV1 {
	return &ControllerV1{}
}

// RecordSave 录单保存
func (c *ControllerV1) RecordSave(ctx context.Context, req *api.RecordSaveReq) (res *api.RecordSaveRes, err error) {
	id, err := service.Order().RecordSave(ctx, &req.RecordSaveInp)
	if err != nil {
		return nil, err
	}
	return &api.RecordSaveRes{Id: id}, nil
}

// Dispatch 派单
func (c *ControllerV1) Dispatch(ctx context.Context, req *api.DispatchReq) (res *api.DispatchRes, err error) {
	err = service.Order().Dispatch(ctx, &req.DispatchInp)
	return &api.DispatchRes{}, err
}

// Reassign 改派
func (c *ControllerV1) Reassign(ctx context.Context, req *api.ReassignReq) (res *api.ReassignRes, err error) {
	err = service.Order().Reassign(ctx, &req.ReassignInp)
	return &api.ReassignRes{}, err
}

// Appoint 预约
func (c *ControllerV1) Appoint(ctx context.Context, req *api.AppointReq) (res *api.AppointRes, err error) {
	err = service.Order().Appoint(ctx, &req.AppointInp)
	return &api.AppointRes{}, err
}

// Visit 上门
func (c *ControllerV1) Visit(ctx context.Context, req *api.VisitReq) (res *api.VisitRes, err error) {
	err = service.Order().Visit(ctx, &req.VisitInp)
	return &api.VisitRes{}, err
}

// Handle 话务处理
func (c *ControllerV1) Handle(ctx context.Context, req *api.HandleReq) (res *api.HandleRes, err error) {
	err = service.Order().Handle(ctx, &req.HandleInp)
	return &api.HandleRes{}, err
}

// Reopen 激活
func (c *ControllerV1) Reopen(ctx context.Context, req *api.ReopenReq) (res *api.ReopenRes, err error) {
	err = service.Order().Reopen(ctx, &req.SimpleIdInp)
	return &api.ReopenRes{}, err
}

// ArchiveChange 状态互转
func (c *ControllerV1) ArchiveChange(ctx context.Context, req *api.ArchiveChangeReq) (res *api.ArchiveChangeRes, err error) {
	err = service.Order().ArchiveChange(ctx, &req.ArchiveChangeInp)
	return &api.ArchiveChangeRes{}, err
}

// AdminSave 修改订单
func (c *ControllerV1) AdminSave(ctx context.Context, req *api.AdminSaveReq) (res *api.AdminSaveRes, err error) {
	err = service.Order().AdminSave(ctx, &req.AdminSaveInp)
	return &api.AdminSaveRes{}, err
}

// Delete 删除订单
func (c *ControllerV1) Delete(ctx context.Context, req *api.DeleteReq) (res *api.DeleteRes, err error) {
	err = service.Order().Delete(ctx, &req.SimpleIdInp)
	return &api.DeleteRes{}, err
}
