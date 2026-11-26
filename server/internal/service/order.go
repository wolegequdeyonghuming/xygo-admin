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

	"github.com/gogf/gf/v2/net/ghttp"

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

	// 查询
	List(ctx context.Context, req *in.ListInp) (*in.ListModel, error)
	View(ctx context.Context, id int64) (*in.DetailModel, error)
	FlowList(ctx context.Context, orderId int64) (*in.FlowListModel, error)
	CommentList(ctx context.Context, orderId int64) (*in.CommentListModel, error)
	CommentAdd(ctx context.Context, req *in.CommentAddInp) error
	CommentDelete(ctx context.Context, id int64) error
	Agents(ctx context.Context) (*in.AgentListModel, error)
	Board(ctx context.Context) (*in.BoardModel, error)
	MyPerms(ctx context.Context) (*in.MyPermModel, error)
	Stats(ctx context.Context) (*in.StatsModel, error)
	DownloadAttachment(ctx context.Context, r *ghttp.Request, orderId int64, attachmentId int64) error

	// 导出与模板
	Export(ctx context.Context, r *ghttp.Request, req *in.ExportInp) error
	TemplateList(ctx context.Context) ([]in.TemplateItem, error)
	TemplateUpload(ctx context.Context, req *in.TemplateUploadInp) (*in.TemplateItem, error)
	TemplateEnable(ctx context.Context, id int64) error
	TemplateDelete(ctx context.Context, id int64) error
	TemplateDownload(ctx context.Context, r *ghttp.Request, id int64) error

	// 通知规则
	NotifyRuleList(ctx context.Context) ([]in.NotifyRuleItem, error)
	NotifyRuleSave(ctx context.Context, req *in.NotifyRuleSaveInp) error

	// 配置
	OrderConfig(ctx context.Context) (*in.ConfigModel, error)
	SaveScope(ctx context.Context, req *in.ScopeSaveInp) error
	SaveScopeBatch(ctx context.Context, req *in.ScopeBatchSaveInp) error
	SavePerm(ctx context.Context, req *in.PermSaveInp) error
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