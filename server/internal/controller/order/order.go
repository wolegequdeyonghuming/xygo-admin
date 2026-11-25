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

	"github.com/gogf/gf/v2/frame/g"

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
// OrderList 订单列表
func (c *ControllerV1) OrderList(ctx context.Context, req *api.OrderListReq) (res *api.OrderListRes, err error) {
	result, err := service.Order().List(ctx, &req.ListInp)
	if err != nil {
		return nil, err
	}
	return &api.OrderListRes{result}, nil
}

// OrderView 订单详情
func (c *ControllerV1) OrderView(ctx context.Context, req *api.OrderViewReq) (res *api.OrderViewRes, err error) {
	result, err := service.Order().View(ctx, req.Id)
	if err != nil {
		return nil, err
	}
	return &api.OrderViewRes{result}, nil
}

// OrderFlowList 流程流水
func (c *ControllerV1) OrderFlowList(ctx context.Context, req *api.OrderFlowListReq) (res *api.OrderFlowListRes, err error) {
	result, err := service.Order().FlowList(ctx, req.OrderId)
	if err != nil {
		return nil, err
	}
	return &api.OrderFlowListRes{result}, nil
}

// OrderCommentList 评论列表
func (c *ControllerV1) OrderCommentList(ctx context.Context, req *api.OrderCommentListReq) (res *api.OrderCommentListRes, err error) {
	result, err := service.Order().CommentList(ctx, req.OrderId)
	if err != nil {
		return nil, err
	}
	return &api.OrderCommentListRes{result}, nil
}

// OrderCommentAdd 新增评论
func (c *ControllerV1) OrderCommentAdd(ctx context.Context, req *api.OrderCommentAddReq) (res *api.OrderCommentAddRes, err error) {
	err = service.Order().CommentAdd(ctx, &req.CommentAddInp)
	return &api.OrderCommentAddRes{}, err
}

// OrderCommentDelete 删除评论
func (c *ControllerV1) OrderCommentDelete(ctx context.Context, req *api.OrderCommentDeleteReq) (res *api.OrderCommentDeleteRes, err error) {
	err = service.Order().CommentDelete(ctx, req.Id)
	return &api.OrderCommentDeleteRes{}, err
}

// OrderAgents 收单员列表
func (c *ControllerV1) OrderAgents(ctx context.Context, req *api.OrderAgentsReq) (res *api.OrderAgentsRes, err error) {
	result, err := service.Order().Agents(ctx)
	if err != nil {
		return nil, err
	}
	return &api.OrderAgentsRes{result}, nil
}

// OrderBoard 派单看板
func (c *ControllerV1) OrderBoard(ctx context.Context, req *api.OrderBoardReq) (res *api.OrderBoardRes, err error) {
	result, err := service.Order().Board(ctx)
	if err != nil {
		return nil, err
	}
	return &api.OrderBoardRes{result}, nil
}

// OrderMyPerm 当前用户权限
func (c *ControllerV1) OrderMyPerm(ctx context.Context, req *api.OrderMyPermReq) (res *api.OrderMyPermRes, err error) {
	result, err := service.Order().MyPerms(ctx)
	if err != nil {
		return nil, err
	}
	return &api.OrderMyPermRes{result}, nil
}

// OrderAttachmentDownload 附件鉴权下载
func (c *ControllerV1) OrderAttachmentDownload(ctx context.Context, req *api.OrderAttachmentDownloadReq) (res *api.OrderAttachmentDownloadRes, err error) {
	err = service.Order().DownloadAttachment(ctx, g.RequestFromCtx(ctx), req.OrderId, req.AttachmentId)
	return &api.OrderAttachmentDownloadRes{}, err
}
