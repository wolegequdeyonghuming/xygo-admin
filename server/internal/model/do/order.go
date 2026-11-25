// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package do

import (
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/os/gtime"
)

// Order is the golang structure of table xy_order for DAO operations like Where/Data.
type Order struct {
	g.Meta            `orm:"table:xy_order, do:true"`
	Id                any         // 主键（时间戳）
	OrderNo           any         // 订单编号
	OrderStatus       any         // 10待派单 20待预约 30待上门 40待话务处理 50待跟进 60未成交 90已完成
	TelemarketerId    any         // 录单话务员
	DispatcherId      any         // 最近派单员
	AgentId           any         // 当前收单员，回 10 时清空
	HandlerId         any         // 当前责任人，0为角色池（派单员）
	ScheduleDate      *gtime.Time // 排单日期
	CustomerName      any         // 客户姓名
	AvailableTimeDesc any         // 可联系时间
	Area              any         // 区县（字典 area）
	InstallAddress    any         // 安装地址
	ContactPhone      any         // 联系电话
	BusinessType      any         // 预约业务
	ExpiryDate        any         // 到期时间
	PrimaryTelNo      any         // 主卡号码
	AppointResult     any         // 预约结果 1成功 2失败
	AppointTime       *gtime.Time // 预约上门时间
	AppointDesc       any         // 预约情况
	VisitResult       any         // 上门结果 1成交 2未成交
	VisitDate         *gtime.Time // 上门日期
	VisitFailReason   any         // 上门未成交原因
	DealtBusinessType any         // 成交业务
	PortingStatus     any         // 携转情况
	CustomerRealName  any         // 客户实际姓名
	CustomerIdNumber  any         // 客户身份证号
	PaidAmount        any         // 实缴额度（元）
	IsRuralOrder      any         // 是否乡下单
	NewPhoneNo        any         // 新开号码
	DeviceSerial      any         // 终端串码
	BroadbandAccount  any         // 宽带账号
	IsCompleted       any         // 是否完工
	SubsidyAmount     any         // 话补
	AgencyNo          any         // 工号
	IsNew             any         // 是否纯新增
	AttachmentId      any         // 附件ID（逗号分隔）
	ArchiveReason     any         // 未成交或待跟进原因
	ArchiveRemark     any         // 处理备注
	LastActionAt      any         // 最后操作时间
	LastActionBy      any         // 最后操作人
	CreatedBy         any         // 创建人
	CreatedAt         any         // 创建时间
	UpdatedAt         any         // 更新时间
	IsDeleted         any         // 是否删除
	Remark            any         // 备注
	HasAppoint        any         // 是否已填预约
}
