// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package orderin

import (
	"github.com/gogf/gf/v2/os/gtime"

	"xygo/internal/model/input/form"
)

// ==================== 通用 ====================

// ActionItem 可执行动作
type ActionItem struct {
	Code    string `json:"code" dc:"动作码"`
	Label   string `json:"label" dc:"按钮文案"`
	Enabled bool   `json:"enabled" dc:"是否可用"`
	Reason  string `json:"reason" dc:"不可用原因"`
}

// ==================== 列表 ====================

// ListInp 订单列表入参
type ListInp struct {
	form.PageReq
	Statuses          string `json:"statuses" dc:"状态，逗号分隔"`
	Keyword           string `json:"keyword" dc:"单号/客户/电话模糊"`
	CustomerName      string `json:"customerName" dc:"客户姓名"`
	ContactPhone      string `json:"contactPhone" dc:"联系电话"`
	Area              *int   `json:"area" dc:"区县"`
	BusinessType      string `json:"businessType" dc:"预约业务"`
	InstallAddress    string `json:"installAddress" dc:"安装地址"`
	OrderNo           string `json:"orderNo" dc:"订单编号"`
	ScheduleDateStart string `json:"scheduleDateStart" dc:"排单日期起"`
	ScheduleDateEnd   string `json:"scheduleDateEnd" dc:"排单日期止"`
	VisitDateStart    string `json:"visitDateStart" dc:"上门日期起"`
	VisitDateEnd      string `json:"visitDateEnd" dc:"上门日期止"`
	CreatedDateStart  string `json:"createdDateStart" dc:"创建日期起"`
	CreatedDateEnd    string `json:"createdDateEnd" dc:"创建日期止"`
	OnlyMine          bool   `json:"onlyMine" dc:"仅我的单"`
	AgentId           int64  `json:"agentId" dc:"收单员筛选"`
	TelemarketerId    int64  `json:"telemarketerId" dc:"话务员筛选"`
	Deleted           bool   `json:"deleted" dc:"查已删除订单"`
	HasAgent          bool   `json:"hasAgent" dc:"只看已派单"`
	LastActionStart   string `json:"lastActionStart" dc:"最近动作日期起"`
	LastActionEnd     string `json:"lastActionEnd" dc:"最近动作日期止"`
}

// ListItem 订单列表项
type ListItem struct {
	Id                int64       `json:"id,string" dc:"主键"`
	OrderNo           string      `json:"orderNo" dc:"订单编号"`
	OrderStatus       int         `json:"orderStatus" dc:"订单状态"`
	StatusName        string      `json:"statusName" dc:"状态名称"`
	CustomerName      string      `json:"customerName" dc:"客户姓名"`
	ContactPhone      string      `json:"contactPhone" dc:"联系电话"`
	Area              int         `json:"area" dc:"区县"`
	AreaLabel         string      `json:"areaLabel" dc:"区县名称"`
	BusinessType      string      `json:"businessType" dc:"预约业务"`
	ScheduleDate      *gtime.Time `json:"scheduleDate" dc:"排单日期"`
	VisitDate         *gtime.Time `json:"visitDate" dc:"上门日期"`
	AppointResult     int         `json:"appointResult" dc:"预约结果"`
	VisitResult       int         `json:"visitResult" dc:"上门结果"`
	TelemarketerId    int64       `json:"telemarketerId" dc:"录单话务员"`
	TelemarketerName  string      `json:"telemarketerName" dc:"录单话务员姓名"`
	AgentId           int64       `json:"agentId" dc:"当前收单员"`
	AgentName         string      `json:"agentName" dc:"当前收单员姓名"`
	HandlerId         int64       `json:"handlerId" dc:"当前责任人"`
	HandlerName       string      `json:"handlerName" dc:"当前责任人姓名"`
	UpdatedAt         int64       `json:"updatedAt" dc:"更新时间"`
	CreatedAt         int64       `json:"createdAt" dc:"创建时间"`
	Actions           []ActionItem `json:"actions" dc:"可执行动作"`
}

// ListModel 订单列表出参
type ListModel struct {
	List []ListItem `json:"list"`
	form.PageRes
}

// ==================== 详情 ====================

// DetailModel 订单详情
type DetailModel struct {
	ListItem
	AvailableTimeDesc string      `json:"availableTimeDesc" dc:"可联系时间"`
	InstallAddress    string      `json:"installAddress" dc:"安装地址"`
	ExpiryDate        string      `json:"expiryDate" dc:"到期时间"`
	PrimaryTelNo      string      `json:"primaryTelNo" dc:"主卡号码"`
	AppointTime       *gtime.Time `json:"appointTime" dc:"预约上门时间"`
	AppointDesc       string      `json:"appointDesc" dc:"预约情况"`
	VisitFailReason   string      `json:"visitFailReason" dc:"上门未成交原因"`
	DealtBusinessType string      `json:"dealtBusinessType" dc:"成交业务"`
	PortingStatus     string      `json:"portingStatus" dc:"携转情况"`
	CustomerRealName  string      `json:"customerRealName" dc:"客户实际姓名"`
	CustomerIdNumber  string      `json:"customerIdNumber" dc:"客户身份证号"`
	PaidAmount        float64     `json:"paidAmount" dc:"实缴额度"`
	IsRuralOrder      int         `json:"isRuralOrder" dc:"是否乡下单"`
	NewPhoneNo        string      `json:"newPhoneNo" dc:"新开号码"`
	DeviceSerial      string      `json:"deviceSerial" dc:"终端串码"`
	BroadbandAccount  string      `json:"broadbandAccount" dc:"宽带账号"`
	IsCompleted       int         `json:"isCompleted" dc:"是否完工"`
	SubsidyAmount     float64     `json:"subsidyAmount" dc:"话补"`
	AgencyNo          string      `json:"agencyNo" dc:"工号"`
	IsNew             string      `json:"isNew" dc:"是否纯新增"`
	AttachmentId      string      `json:"attachmentId" dc:"附件ID"`
	ArchiveReason     string      `json:"archiveReason" dc:"未成交或待跟进原因"`
	ArchiveRemark     string      `json:"archiveRemark" dc:"处理备注"`
	Remark            string      `json:"remark" dc:"备注"`
	CreatedBy         int64       `json:"createdBy" dc:"创建人"`
	DispatcherId      int64       `json:"dispatcherId" dc:"最近派单员"`
	DispatcherName    string      `json:"dispatcherName" dc:"最近派单员姓名"`
}

// ==================== 流水 ====================

// FlowItem 流程流水
type FlowItem struct {
	Id           int64  `json:"id,string" dc:"主键"`
	Action       string `json:"action" dc:"动作码"`
	ActionName   string `json:"actionName" dc:"动作名称"`
	FromStatus   int    `json:"fromStatus" dc:"原状态"`
	ToStatus     int    `json:"toStatus" dc:"新状态"`
	OperatorId   int64  `json:"operatorId" dc:"操作人"`
	OperatorName string `json:"operatorName" dc:"操作人姓名"`
	OwnerId      int64  `json:"ownerId" dc:"责任人"`
	TargetUserId int64  `json:"targetUserId" dc:"动作对象"`
	Remark       string `json:"remark" dc:"备注"`
	Payload      string `json:"payload" dc:"字段快照"`
	CreatedAt    int64  `json:"createdAt" dc:"时间"`
}

// FlowListModel 流程流水出参
type FlowListModel struct {
	List []FlowItem `json:"list"`
}

// FlowListInp 流程流水入参
type FlowListInp struct {
	OrderId int64 `json:"orderId" v:"required#订单ID不能为空" dc:"订单ID"`
}

// ==================== 评论 ====================

// CommentItem 评论项
type CommentItem struct {
	Id        int64  `json:"id,string" dc:"主键"`
	UserId    int64  `json:"userId" dc:"操作人"`
	UserName  string `json:"userName" dc:"操作人姓名"`
	Content   string `json:"content" dc:"内容"`
	CreatedAt int64  `json:"createdAt" dc:"时间"`
}

// CommentListInp 评论列表入参
type CommentListInp struct {
	OrderId int64 `json:"orderId" v:"required#订单ID不能为空" dc:"订单ID"`
}

// CommentListModel 评论列表出参
type CommentListModel struct {
	List []CommentItem `json:"list"`
}

// CommentAddInp 新增评论入参
type CommentAddInp struct {
	OrderId int64  `json:"orderId" v:"required#订单ID不能为空" dc:"订单ID"`
	Step    string `json:"step" dc:"所属步骤"`
	Content string `json:"content" v:"required#评论内容不能为空" dc:"内容"`
}

// CommentDeleteInp 删除评论入参
type CommentDeleteInp struct {
	Id int64 `json:"id" v:"required#评论ID不能为空" dc:"评论ID"`
}

// ==================== 动作入参 ====================

// RecordSaveInp 录单保存
type RecordSaveInp struct {
	Id                int64       `json:"id" dc:"订单ID，空则新增"`
	ScheduleDate      *gtime.Time `json:"scheduleDate" dc:"排单日期"`
	CustomerName      string      `json:"customerName" v:"required#客户姓名不能为空" dc:"客户姓名"`
	AvailableTimeDesc string      `json:"availableTimeDesc" dc:"可联系时间"`
	Area              int         `json:"area" dc:"区县"`
	InstallAddress    string      `json:"installAddress" dc:"安装地址"`
	ContactPhone      string      `json:"contactPhone" v:"required#联系电话不能为空" dc:"联系电话"`
	BusinessType      string      `json:"businessType" dc:"预约业务"`
	ExpiryDate        string      `json:"expiryDate" dc:"到期时间"`
	PrimaryTelNo      string      `json:"primaryTelNo" dc:"主卡号码"`
	Remark            string      `json:"remark" dc:"备注"`
}

// DispatchInp 派单
type DispatchInp struct {
	Id      int64  `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	AgentId int64  `json:"agentId" v:"required|min:1#收单员不能为空|收单员不能为空" dc:"收单员"`
	Remark  string `json:"remark" dc:"派单备注"`
}

// ReassignInp 改派
type ReassignInp struct {
	Id      int64  `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	AgentId int64  `json:"agentId" v:"required|min:1#收单员不能为空|收单员不能为空" dc:"收单员"`
	Remark  string `json:"remark" dc:"改派备注"`
}

// AppointInp 预约
type AppointInp struct {
	Id          int64       `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	Result      int         `json:"result" v:"in:1,2#预约结果不正确" dc:"1成功 2失败"`
	AppointTime *gtime.Time `json:"appointTime" dc:"预约上门时间"`
	AppointDesc string      `json:"appointDesc" dc:"预约情况，失败原因写这里"`
}

// VisitInp 上门
type VisitInp struct {
	Id                int64       `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	Result            int         `json:"result" v:"in:1,2#上门结果不正确" dc:"1成交 2未成交"`
	VisitDate         *gtime.Time `json:"visitDate" dc:"上门日期"`
	VisitFailReason   string      `json:"visitFailReason" dc:"未成交原因"`
	DealtBusinessType string      `json:"dealtBusinessType" dc:"成交业务"`
	PortingStatus     string      `json:"portingStatus" dc:"携转情况"`
	CustomerRealName  string      `json:"customerRealName" dc:"客户实际姓名"`
	CustomerIdNumber  string      `json:"customerIdNumber" dc:"客户身份证号"`
	PaidAmount        *float64    `json:"paidAmount" dc:"实缴额度"`
	IsRuralOrder      *int        `json:"isRuralOrder" dc:"是否乡下单"`
	NewPhoneNo        string      `json:"newPhoneNo" dc:"新开号码"`
	DeviceSerial      string      `json:"deviceSerial" dc:"终端串码"`
	BroadbandAccount  string      `json:"broadbandAccount" dc:"宽带账号"`
	IsCompleted       *int        `json:"isCompleted" dc:"是否完工"`
	SubsidyAmount     *float64    `json:"subsidyAmount" dc:"话补"`
	AgencyNo          string      `json:"agencyNo" dc:"工号"`
	IsNew             string      `json:"isNew" dc:"是否纯新增"`
	AttachmentId      string      `json:"attachmentId" dc:"附件ID"`
	Update            bool        `json:"update" dc:"true=编辑完工"`
}

// HandleInp 话务处理
type HandleInp struct {
	Id            int64  `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	Outcome       string `json:"outcome" v:"required|in:close,follow,reschedule#处理结果不正确" dc:"close/follow/reschedule"`
	ArchiveReason string `json:"archiveReason" dc:"未成交或待跟进原因"`
	ArchiveRemark string `json:"archiveRemark" dc:"处理备注"`
	// 二次排单时允许修改录单资料
	ScheduleDate      *gtime.Time `json:"scheduleDate" dc:"排单日期"`
	CustomerName      string      `json:"customerName" dc:"客户姓名"`
	AvailableTimeDesc string      `json:"availableTimeDesc" dc:"可联系时间"`
	Area              int         `json:"area" dc:"区县"`
	InstallAddress    string      `json:"installAddress" dc:"安装地址"`
	ContactPhone      string      `json:"contactPhone" dc:"联系电话"`
	BusinessType      string      `json:"businessType" dc:"预约业务"`
	ExpiryDate        string      `json:"expiryDate" dc:"到期时间"`
	PrimaryTelNo      string      `json:"primaryTelNo" dc:"主卡号码"`
}

// SimpleIdInp 只带 ID 的入参
type SimpleIdInp struct {
	Id     int64  `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	Remark string `json:"remark" dc:"备注"`
}

// ArchiveChangeInp 归档状态互转
type ArchiveChangeInp struct {
	Id        int64  `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	ToStatus  int    `json:"toStatus" v:"required|in:50,60#目标状态不正确" dc:"50待跟进 60未成交"`
	Remark    string `json:"remark" dc:"备注"`
}

// AdminSaveInp 管理员修改
type AdminSaveInp struct {
	Id                int64       `json:"id" v:"required#订单ID不能为空" dc:"订单ID"`
	OrderStatus       int         `json:"orderStatus" dc:"目标状态"`
	ScheduleDate      *gtime.Time `json:"scheduleDate" dc:"排单日期"`
	CustomerName      string      `json:"customerName" dc:"客户姓名"`
	AvailableTimeDesc string      `json:"availableTimeDesc" dc:"可联系时间"`
	Area              int         `json:"area" dc:"区县"`
	InstallAddress    string      `json:"installAddress" dc:"安装地址"`
	ContactPhone      string      `json:"contactPhone" dc:"联系电话"`
	BusinessType      string      `json:"businessType" dc:"预约业务"`
	ExpiryDate        string      `json:"expiryDate" dc:"到期时间"`
	PrimaryTelNo      string      `json:"primaryTelNo" dc:"主卡号码"`
	TelemarketerId    int64       `json:"telemarketerId" dc:"录单话务员"`
	DispatcherId      int64       `json:"dispatcherId" dc:"最近派单员"`
	AgentId           int64       `json:"agentId" dc:"当前收单员"`
	HandlerId         int64       `json:"handlerId" dc:"当前责任人"`
	AppointResult     int         `json:"appointResult" dc:"预约结果"`
	AppointTime       *gtime.Time `json:"appointTime" dc:"预约上门时间"`
	AppointDesc       string      `json:"appointDesc" dc:"预约情况"`
	VisitResult       int         `json:"visitResult" dc:"上门结果"`
	VisitDate         *gtime.Time `json:"visitDate" dc:"上门日期"`
	VisitFailReason   string      `json:"visitFailReason" dc:"未成交原因"`
	DealtBusinessType string      `json:"dealtBusinessType" dc:"成交业务"`
	PortingStatus     string      `json:"portingStatus" dc:"携转情况"`
	CustomerRealName  string      `json:"customerRealName" dc:"客户实际姓名"`
	CustomerIdNumber  string      `json:"customerIdNumber" dc:"客户身份证号"`
	PaidAmount        *float64    `json:"paidAmount" dc:"实缴额度"`
	IsRuralOrder      *int        `json:"isRuralOrder" dc:"是否乡下单"`
	NewPhoneNo        string      `json:"newPhoneNo" dc:"新开号码"`
	DeviceSerial      string      `json:"deviceSerial" dc:"终端串码"`
	BroadbandAccount  string      `json:"broadbandAccount" dc:"宽带账号"`
	IsCompleted       *int        `json:"isCompleted" dc:"是否完工"`
	SubsidyAmount     *float64    `json:"subsidyAmount" dc:"话补"`
	AgencyNo          string      `json:"agencyNo" dc:"工号"`
	IsNew             string      `json:"isNew" dc:"是否纯新增"`
	AttachmentId      string      `json:"attachmentId" dc:"附件ID"`
	ArchiveReason     string      `json:"archiveReason" dc:"未成交或待跟进原因"`
	ArchiveRemark     string      `json:"archiveRemark" dc:"处理备注"`
	Remark            string      `json:"remark" dc:"备注"`
}

// ==================== 派单看板 ====================

// BoardOrder 看板订单项
type BoardOrder struct {
	Id           int64       `json:"id,string" dc:"订单ID"`
	OrderNo      string      `json:"orderNo" dc:"订单编号"`
	CustomerName string      `json:"customerName" dc:"客户姓名"`
	OrderStatus  int         `json:"orderStatus" dc:"状态"`
	StatusName   string      `json:"statusName" dc:"状态名称"`
	AppointTime  *gtime.Time `json:"appointTime" dc:"预约上门时间"`
	VisitDate    *gtime.Time `json:"visitDate" dc:"上门日期"`
	Area         int         `json:"area" dc:"区县"`
	AreaLabel    string      `json:"areaLabel" dc:"区县名称"`
}

// BoardAgent 收单员待办
type BoardAgent struct {
	AgentId      int64        `json:"agentId" dc:"收单员"`
	AgentName    string       `json:"agentName" dc:"收单员姓名"`
	PendingCount int          `json:"pendingCount" dc:"待办数"`
	Orders       []BoardOrder `json:"orders" dc:"待办明细"`
}

// BoardModel 派单看板出参
type BoardModel struct {
	List []BoardAgent `json:"list"`
}

// AgentItem 收单员
type AgentItem struct {
	Id   int64  `json:"id" dc:"用户ID"`
	Name string `json:"name" dc:"姓名"`
}

// AgentListModel 收单员列表出参
type AgentListModel struct {
	List []AgentItem `json:"list"`
}

// MyPermModel 当前用户权限出参
type MyPermModel struct {
	Perms map[string]bool `json:"perms" dc:"权限开关"`
}
// TemplateItem 导出模板项
type TemplateItem struct {
	Id           int64  `json:"id,string" dc:"主键"`
	Name         string `json:"name" dc:"模板名称"`
	AttachmentId int64  `json:"attachmentId,string" dc:"附件ID"`
	ColumnMap    string `json:"columnMap" dc:"表头字段映射"`
	IsEnabled    int    `json:"isEnabled" dc:"是否启用"`
	Remark       string `json:"remark" dc:"备注"`
	UpdatedAt    int64  `json:"updatedAt" dc:"更新时间"`
}

// TemplateUploadInp 上传模板入参
type TemplateUploadInp struct {
	AttachmentId int64  `json:"attachmentId" v:"required#附件不能为空" dc:"附件ID"`
	Name         string `json:"name" dc:"模板名称"`
	Remark       string `json:"remark" dc:"备注"`
}

// TemplateIdInp 模板 ID 入参
type TemplateIdInp struct {
	Id int64 `json:"id" v:"required#模板ID不能为空" dc:"模板ID"`
}
// NotifyRuleItem 通知规则
type NotifyRuleItem struct {
	Id              int64  `json:"id,string" dc:"主键"`
	Action          string `json:"action" dc:"动作码"`
	ActionName      string `json:"actionName" dc:"动作名称"`
	Enabled         int    `json:"enabled" dc:"是否启用"`
	ReceiverJson    string `json:"receiverJson" dc:"通知对象 JSON"`
	TitleTemplate   string `json:"titleTemplate" dc:"标题模板"`
	ContentTemplate string `json:"contentTemplate" dc:"内容模板"`
	Remark          string `json:"remark" dc:"备注"`
}

// NotifyRuleSaveInp 保存通知规则
type NotifyRuleSaveInp struct {
	Id              int64  `json:"id" dc:"主键，空则按 action 更新"`
	Action          string `json:"action" v:"required#动作不能为空" dc:"动作码"`
	Enabled         int    `json:"enabled" dc:"是否启用"`
	ReceiverJson    string `json:"receiverJson" dc:"通知对象 JSON"`
	TitleTemplate   string `json:"titleTemplate" dc:"标题模板"`
	ContentTemplate string `json:"contentTemplate" dc:"内容模板"`
	Remark          string `json:"remark" dc:"备注"`
}
// RoleItem 角色项
type RoleItem struct {
	Id   int64  `json:"id,string" dc:"角色ID"`
	Name string `json:"name" dc:"角色名称"`
	Key  string `json:"key" dc:"角色标识"`
}

// PermItem 权限项
type PermItem struct {
	RoleKey    string `json:"roleKey" dc:"角色"`
	PermKey    string `json:"permKey" dc:"权限键"`
	CanOperate int    `json:"canOperate" dc:"是否允许"`
}

// ScopeItem 数据范围项
type ScopeItem struct {
	RoleKey      string `json:"roleKey" dc:"角色"`
	ScopeType    string `json:"scopeType" dc:"范围类型"`
	StatusFilter string `json:"statusFilter" dc:"状态过滤"`
}

// ConfigModel 订单配置
type ConfigModel struct {
	Roles  []RoleItem  `json:"roles"`
	Perms  []PermItem  `json:"perms"`
	Scopes []ScopeItem `json:"scopes"`
}

// ScopeSaveInp 保存数据范围
type ScopeSaveInp struct {
	RoleKey      string `json:"roleKey" v:"required#角色不能为空" dc:"角色"`
	ScopeType    string `json:"scopeType" v:"required#范围不能为空" dc:"范围类型"`
	StatusFilter string `json:"statusFilter" dc:"状态过滤"`
}

// PermSaveItem 权限保存项
type PermSaveItem struct {
	RoleKey    string `json:"roleKey" dc:"角色"`
	PermKey    string `json:"permKey" dc:"权限键"`
	CanOperate int    `json:"canOperate" dc:"是否允许"`
}

// PermSaveInp 保存权限
type PermSaveInp struct {
	Items []PermSaveItem `json:"items" v:"required#权限项不能为空" dc:"权限项"`
}
// ExportInp 导出入参，不带分页校验
type ExportInp struct {
	Statuses          string `json:"statuses" dc:"状态，逗号分隔"`
	Keyword           string `json:"keyword" dc:"单号/客户/电话模糊"`
	CustomerName      string `json:"customerName" dc:"客户姓名"`
	ContactPhone      string `json:"contactPhone" dc:"联系电话"`
	Area              *int   `json:"area" dc:"区县"`
	OrderNo           string `json:"orderNo" dc:"订单编号"`
	BusinessType      string `json:"businessType" dc:"预约业务"`
	InstallAddress    string `json:"installAddress" dc:"安装地址"`
	ScheduleDateStart string `json:"scheduleDateStart" dc:"排单日期起"`
	ScheduleDateEnd   string `json:"scheduleDateEnd" dc:"排单日期止"`
	VisitDateStart    string `json:"visitDateStart" dc:"上门日期起"`
	VisitDateEnd      string `json:"visitDateEnd" dc:"上门日期止"`
	CreatedDateStart  string `json:"createdDateStart" dc:"创建日期起"`
	CreatedDateEnd    string `json:"createdDateEnd" dc:"创建日期止"`
	OnlyMine          bool   `json:"onlyMine" dc:"仅我的单"`
	AgentId           int64  `json:"agentId" dc:"收单员筛选"`
	TelemarketerId    int64  `json:"telemarketerId" dc:"话务员筛选"`
}

// ToListInp 转成列表筛选入参
func (e *ExportInp) ToListInp() *ListInp {
	if e == nil {
		return &ListInp{}
	}
	return &ListInp{
		Statuses:          e.Statuses,
		Keyword:           e.Keyword,
		CustomerName:      e.CustomerName,
		ContactPhone:      e.ContactPhone,
		Area:              e.Area,
		BusinessType:      e.BusinessType,
		InstallAddress:    e.InstallAddress,
		ScheduleDateStart: e.ScheduleDateStart,
		ScheduleDateEnd:   e.ScheduleDateEnd,
		VisitDateStart:    e.VisitDateStart,
		VisitDateEnd:      e.VisitDateEnd,
		CreatedDateStart:  e.CreatedDateStart,
		CreatedDateEnd:    e.CreatedDateEnd,
		OrderNo:           e.OrderNo,
		OnlyMine:          e.OnlyMine,
		AgentId:           e.AgentId,
		TelemarketerId:    e.TelemarketerId,
	}
}
// ScopeSaveItem 数据范围保存项
type ScopeSaveItem struct {
	RoleKey      string `json:"roleKey" dc:"角色"`
	ScopeType    string `json:"scopeType" dc:"范围类型"`
	StatusFilter string `json:"statusFilter" dc:"状态过滤"`
}

// ScopeBatchSaveInp 批量保存数据范围
type ScopeBatchSaveInp struct {
	Items []ScopeSaveItem `json:"items" v:"required#数据范围不能为空" dc:"数据范围项"`
}
// StatsModel 首页统计，一条 SQL 条件聚合
type StatsModel struct {
	TodayRecord     int `json:"todayRecord" dc:"今日录单"`
	MonthRecord     int `json:"monthRecord" dc:"本月录单"`
	AllRecord       int `json:"allRecord" dc:"所有录单"`
	TodayVisit      int `json:"todayVisit" dc:"今日上门"`
	TodayCompleted  int `json:"todayCompleted" dc:"今日完成"`
	PendingAppoint  int `json:"pendingAppoint" dc:"待预约"`
	PendingVisit    int `json:"pendingVisit" dc:"待上门"`
	Completed       int `json:"completed" dc:"已完成"`
	PendingDispatch int `json:"pendingDispatch" dc:"待派单"`
	Dispatched      int `json:"dispatched" dc:"已派单，有收单员的单"`
}