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
// OrderListReq 订单列表
type OrderListReq struct {
	g.Meta `path:"/admin/order/list" method:"get" tags:"Order" summary:"订单列表"`
	in.ListInp
}

// OrderListRes 订单列表出参
type OrderListRes struct {
	*in.ListModel
}

// OrderViewReq 订单详情
type OrderViewReq struct {
	g.Meta `path:"/admin/order/view" method:"get" tags:"Order" summary:"订单详情"`
	Id int64 `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
}

// OrderViewRes 订单详情出参
type OrderViewRes struct {
	*in.DetailModel
}

// OrderFlowListReq 流程流水
type OrderFlowListReq struct {
	g.Meta `path:"/admin/order/flow/list" method:"get" tags:"Order" summary:"流程流水"`
	in.FlowListInp
}

// OrderFlowListRes 流程流水出参
type OrderFlowListRes struct {
	*in.FlowListModel
}

// OrderCommentListReq 评论列表
type OrderCommentListReq struct {
	g.Meta `path:"/admin/order/comment/list" method:"get" tags:"Order" summary:"评论列表"`
	in.CommentListInp
}

// OrderCommentListRes 评论列表出参
type OrderCommentListRes struct {
	*in.CommentListModel
}

// OrderCommentAddReq 新增评论
type OrderCommentAddReq struct {
	g.Meta `path:"/admin/order/comment/add" method:"post" tags:"Order" summary:"新增评论"`
	in.CommentAddInp
}

// OrderCommentAddRes 新增评论出参
type OrderCommentAddRes struct{}

// OrderCommentDeleteReq 删除评论
type OrderCommentDeleteReq struct {
	g.Meta `path:"/admin/order/comment/delete" method:"post" tags:"Order" summary:"删除评论"`
	in.CommentDeleteInp
}

// OrderCommentDeleteRes 删除评论出参
type OrderCommentDeleteRes struct{}

// OrderAgentsReq 收单员列表
type OrderAgentsReq struct {
	g.Meta `path:"/admin/order/agents" method:"get" tags:"Order" summary:"收单员列表"`
}

// OrderAgentsRes 收单员列表出参
type OrderAgentsRes struct {
	*in.AgentListModel
}

// OrderBoardReq 派单看板
type OrderBoardReq struct {
	g.Meta `path:"/admin/order/dispatch/board" method:"get" tags:"Order" summary:"派单看板"`
}

// OrderBoardRes 派单看板出参
type OrderBoardRes struct {
	*in.BoardModel
}

// OrderMyPermReq 当前用户权限
type OrderMyPermReq struct {
	g.Meta `path:"/admin/order/my-perm" method:"get" tags:"Order" summary:"当前用户订单权限"`
}

// OrderMyPermRes 当前用户权限出参
type OrderMyPermRes struct {
	*in.MyPermModel
}

// OrderAttachmentDownloadReq 附件下载
type OrderAttachmentDownloadReq struct {
	g.Meta `path:"/admin/order/attachment/download" method:"get" tags:"Order" summary:"附件鉴权下载"`
	OrderId      int64 `json:"orderId" v:"required#订单ID不能为空" dc:"订单ID"`
	AttachmentId int64 `json:"attachmentId" v:"required#附件ID不能为空" dc:"附件ID"`
}

// OrderAttachmentDownloadRes 附件下载出参
type OrderAttachmentDownloadRes struct{}
// OrderExportReq 订单导出
type OrderExportReq struct {
	g.Meta `path:"/admin/order/export" method:"get" tags:"Order" summary:"订单导出"`
	in.ExportInp
}

// OrderExportRes 订单导出出参
type OrderExportRes struct{}

// OrderTemplateListReq 模板列表
type OrderTemplateListReq struct {
	g.Meta `path:"/admin/order/template/list" method:"get" tags:"Order" summary:"导出模板列表"`
}

// OrderTemplateListRes 模板列表出参
type OrderTemplateListRes struct {
	List []in.TemplateItem `json:"list"`
}

// OrderTemplateUploadReq 上传模板
type OrderTemplateUploadReq struct {
	g.Meta `path:"/admin/order/template/upload" method:"post" tags:"Order" summary:"上传导出模板"`
	in.TemplateUploadInp
}

// OrderTemplateUploadRes 上传模板出参
type OrderTemplateUploadRes struct {
	*in.TemplateItem
}

// OrderTemplateEnableReq 启用模板
type OrderTemplateEnableReq struct {
	g.Meta `path:"/admin/order/template/enable" method:"post" tags:"Order" summary:"启用导出模板"`
	in.TemplateIdInp
}

// OrderTemplateEnableRes 启用模板出参
type OrderTemplateEnableRes struct{}

// OrderTemplateDeleteReq 删除模板
type OrderTemplateDeleteReq struct {
	g.Meta `path:"/admin/order/template/delete" method:"post" tags:"Order" summary:"删除导出模板"`
	in.TemplateIdInp
}

// OrderTemplateDeleteRes 删除模板出参
type OrderTemplateDeleteRes struct{}

// OrderTemplateDownloadReq 下载模板
type OrderTemplateDownloadReq struct {
	g.Meta `path:"/admin/order/template/download" method:"get" tags:"Order" summary:"下载导出模板"`
	Id int64 `json:"id" dc:"模板ID，空则下载内置模板"`
}

// OrderTemplateDownloadRes 下载模板出参
type OrderTemplateDownloadRes struct{}
// OrderNotifyRuleListReq 通知规则列表
type OrderNotifyRuleListReq struct {
	g.Meta `path:"/admin/order/notify/rule/list" method:"get" tags:"Order" summary:"通知规则列表"`
}

// OrderNotifyRuleListRes 通知规则列表出参
type OrderNotifyRuleListRes struct {
	List []in.NotifyRuleItem `json:"list"`
}

// OrderNotifyRuleSaveReq 保存通知规则
type OrderNotifyRuleSaveReq struct {
	g.Meta `path:"/admin/order/notify/rule/save" method:"post" tags:"Order" summary:"保存通知规则"`
	in.NotifyRuleSaveInp
}

// OrderNotifyRuleSaveRes 保存通知规则出参
type OrderNotifyRuleSaveRes struct{}
// OrderConfigReq 读取配置
type OrderConfigReq struct {
	g.Meta `path:"/admin/order/config" method:"get" tags:"Order" summary:"订单配置"`
}

// OrderConfigRes 读取配置出参
type OrderConfigRes struct {
	*in.ConfigModel
}

// OrderScopeSaveReq 保存数据范围
type OrderScopeSaveReq struct {
	g.Meta `path:"/admin/order/config/scope/save" method:"post" tags:"Order" summary:"保存数据范围"`
	in.ScopeSaveInp
}

// OrderScopeSaveRes 保存数据范围出参
type OrderScopeSaveRes struct{}

// OrderPermSaveReq 保存权限
type OrderPermSaveReq struct {
	g.Meta `path:"/admin/order/config/perm/save" method:"post" tags:"Order" summary:"保存订单权限"`
	in.PermSaveInp
}

// OrderPermSaveRes 保存权限出参
type OrderPermSaveRes struct{}
// OrderScopeBatchSaveReq 批量保存数据范围
type OrderScopeBatchSaveReq struct {
	g.Meta `path:"/admin/order/config/scope/batch-save" method:"post" tags:"Order" summary:"批量保存数据范围"`
	in.ScopeBatchSaveInp
}

// OrderScopeBatchSaveRes 批量保存数据范围出参
type OrderScopeBatchSaveRes struct{}
// OrderStatsReq 首页统计
type OrderStatsReq struct {
	g.Meta `path:"/admin/order/stats" method:"get" tags:"Order" summary:"首页统计"`
}

// OrderStatsRes 首页统计出参
type OrderStatsRes struct {
	in.StatsModel
}
