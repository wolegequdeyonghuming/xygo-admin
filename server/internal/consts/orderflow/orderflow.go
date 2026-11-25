// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package orderflow

// ============================================
// 订单流程状态
// ============================================

const (
	StatusPendingDispatch = 10 // 待派单
	StatusPendingAppoint  = 20 // 待预约
	StatusPendingVisit    = 30 // 待上门
	StatusPendingHandle   = 40 // 待话务处理
	StatusPendingFollow   = 50 // 待跟进
	StatusClosed          = 60 // 未成交
	StatusCompleted       = 90 // 已完成
)

// StatusNameMap 状态名称
var StatusNameMap = map[int]string{
	StatusPendingDispatch: "待派单",
	StatusPendingAppoint:  "待预约",
	StatusPendingVisit:    "待上门",
	StatusPendingHandle:   "待话务处理",
	StatusPendingFollow:   "待跟进",
	StatusClosed:          "未成交",
	StatusCompleted:       "已完成",
}

// StatusColorMap 状态标签颜色
var StatusColorMap = map[int]string{
	StatusPendingDispatch: "info",
	StatusPendingAppoint:  "warning",
	StatusPendingVisit:    "warning",
	StatusPendingHandle:   "danger",
	StatusPendingFollow:   "info",
	StatusClosed:          "info",
	StatusCompleted:       "success",
}

// ============================================
// 动作码
// ============================================

const (
	ActionRecordCreate     = "record.create"
	ActionRecordUpdate     = "record.update"
	ActionDispatch         = "dispatch"
	ActionReassign         = "reassign"
	ActionAppoint          = "appoint"
	ActionVisit            = "visit"
	ActionVisitUpdate      = "visit.update"
	ActionHandleClose      = "handle.close"
	ActionHandleFollow     = "handle.follow"
	ActionHandleReschedule = "handle.reschedule"
	ActionReopen           = "reopen"
	ActionArchiveChange    = "archive.change"
	ActionDelete           = "delete"
	ActionAdminEdit        = "admin.edit"
)

// ActionNameMap 动作中文名（流水与时间线共用）
var ActionNameMap = map[string]string{
	ActionRecordCreate:     "录单",
	ActionRecordUpdate:     "修改资料",
	ActionDispatch:         "派单",
	ActionReassign:         "改派",
	ActionAppoint:          "预约",
	ActionVisit:            "上门",
	ActionVisitUpdate:      "编辑完工",
	ActionHandleClose:      "转未成交",
	ActionHandleFollow:     "转待跟进",
	ActionHandleReschedule: "二次排单",
	ActionReopen:           "激活",
	ActionArchiveChange:    "状态互转",
	ActionDelete:           "删除",
	ActionAdminEdit:        "修改",
}

// ============================================
// 权限键
// ============================================

const (
	PermRecord        = "record"
	PermDispatch      = "dispatch"
	PermAppoint       = "appoint"
	PermVisit         = "visit"
	PermHandle        = "handle"
	PermReopen        = "reopen"
	PermArchiveChange = "archiveChange"
	PermDelete        = "delete"
	PermExport        = "export"
	PermCommentAdd    = "commentAdd"
	PermCommentDelete = "commentDelete"
	PermAdminEdit     = "adminEdit"
)

// ============================================
// 数据范围类型
// ============================================

const (
	ScopeAll        = "all"
	ScopeOwnRecord  = "own_record"
	ScopeOwnAgent   = "own_agent"
	ScopeOwnRelated = "own_related"
)

// ============================================
// 角色 key
// ============================================

const RoleDispatcher = "dispatcher"
