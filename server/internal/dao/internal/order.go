// ==========================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// ==========================================================================

package internal

import (
	"context"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/frame/g"
)

// OrderDao is the data access object for the table xy_order.
type OrderDao struct {
	table    string             // table is the underlying table name of the DAO.
	group    string             // group is the database configuration group name of the current DAO.
	columns  OrderColumns       // columns contains all the column names of Table for convenient usage.
	handlers []gdb.ModelHandler // handlers for customized model modification.
}

// OrderColumns defines and stores column names for the table xy_order.
type OrderColumns struct {
	Id                string // 主键（时间戳）
	OrderNo           string // 订单编号
	OrderStatus       string // 10待派单 20待预约 30待上门 40待话务处理 50待跟进 60未成交 90已完成
	TelemarketerId    string // 录单话务员
	DispatcherId      string // 最近派单员
	AgentId           string // 当前收单员，回 10 时清空
	HandlerId         string // 当前责任人，0为角色池（派单员）
	ScheduleDate      string // 排单日期
	CustomerName      string // 客户姓名
	AvailableTimeDesc string // 可联系时间
	Area              string // 区县（字典 area）
	InstallAddress    string // 安装地址
	ContactPhone      string // 联系电话
	BusinessType      string // 预约业务
	ExpiryDate        string // 到期时间
	PrimaryTelNo      string // 主卡号码
	AppointResult     string // 预约结果 1成功 2失败
	AppointTime       string // 预约上门时间
	AppointDesc       string // 预约情况
	VisitResult       string // 上门结果 1成交 2未成交
	VisitDate         string // 上门日期
	VisitFailReason   string // 上门未成交原因
	DealtBusinessType string // 成交业务
	PortingStatus     string // 携转情况
	CustomerRealName  string // 客户实际姓名
	CustomerIdNumber  string // 客户身份证号
	PaidAmount        string // 实缴额度（元）
	IsRuralOrder      string // 是否乡下单
	NewPhoneNo        string // 新开号码
	DeviceSerial      string // 终端串码
	BroadbandAccount  string // 宽带账号
	IsCompleted       string // 是否完工
	SubsidyAmount     string // 话补
	AgencyNo          string // 工号
	IsNew             string // 是否纯新增
	AttachmentId      string // 附件ID（逗号分隔）
	ArchiveReason     string // 未成交或待跟进原因
	ArchiveRemark     string // 处理备注
	LastActionAt      string // 最后操作时间
	LastActionBy      string // 最后操作人
	CreatedBy         string // 创建人
	CreatedAt         string // 创建时间
	UpdatedAt         string // 更新时间
	IsDeleted         string // 是否删除
	Remark            string // 备注
	HasAppoint        string // 是否已填预约
}

// orderColumns holds the columns for the table xy_order.
var orderColumns = OrderColumns{
	Id:                "id",
	OrderNo:           "order_no",
	OrderStatus:       "order_status",
	TelemarketerId:    "telemarketer_id",
	DispatcherId:      "dispatcher_id",
	AgentId:           "agent_id",
	HandlerId:         "handler_id",
	ScheduleDate:      "schedule_date",
	CustomerName:      "customer_name",
	AvailableTimeDesc: "available_time_desc",
	Area:              "area",
	InstallAddress:    "install_address",
	ContactPhone:      "contact_phone",
	BusinessType:      "business_type",
	ExpiryDate:        "expiry_date",
	PrimaryTelNo:      "primary_tel_no",
	AppointResult:     "appoint_result",
	AppointTime:       "appoint_time",
	AppointDesc:       "appoint_desc",
	VisitResult:       "visit_result",
	VisitDate:         "visit_date",
	VisitFailReason:   "visit_fail_reason",
	DealtBusinessType: "dealt_business_type",
	PortingStatus:     "porting_status",
	CustomerRealName:  "customer_real_name",
	CustomerIdNumber:  "customer_id_number",
	PaidAmount:        "paid_amount",
	IsRuralOrder:      "is_rural_order",
	NewPhoneNo:        "new_phone_no",
	DeviceSerial:      "device_serial",
	BroadbandAccount:  "broadband_account",
	IsCompleted:       "is_completed",
	SubsidyAmount:     "subsidy_amount",
	AgencyNo:          "agency_no",
	IsNew:             "is_new",
	AttachmentId:      "attachment_id",
	ArchiveReason:     "archive_reason",
	ArchiveRemark:     "archive_remark",
	LastActionAt:      "last_action_at",
	LastActionBy:      "last_action_by",
	CreatedBy:         "created_by",
	CreatedAt:         "created_at",
	UpdatedAt:         "updated_at",
	IsDeleted:         "is_deleted",
	Remark:            "remark",
	HasAppoint:        "has_appoint",
}

// NewOrderDao creates and returns a new DAO object for table data access.
func NewOrderDao(handlers ...gdb.ModelHandler) *OrderDao {
	return &OrderDao{
		group:    "default",
		table:    "xy_order",
		columns:  orderColumns,
		handlers: handlers,
	}
}

// DB retrieves and returns the underlying raw database management object of the current DAO.
func (dao *OrderDao) DB() gdb.DB {
	return g.DB(dao.group)
}

// Table returns the table name of the current DAO.
func (dao *OrderDao) Table() string {
	return dao.table
}

// Columns returns all column names of the current DAO.
func (dao *OrderDao) Columns() OrderColumns {
	return dao.columns
}

// Group returns the database configuration group name of the current DAO.
func (dao *OrderDao) Group() string {
	return dao.group
}

// Ctx creates and returns a Model for the current DAO. It automatically sets the context for the current operation.
func (dao *OrderDao) Ctx(ctx context.Context) *gdb.Model {
	model := dao.DB().Model(dao.table)
	for _, handler := range dao.handlers {
		model = handler(model)
	}
	return model.Safe().Ctx(ctx)
}

// Transaction wraps the transaction logic using function f.
// It rolls back the transaction and returns the error if function f returns a non-nil error.
// It commits the transaction and returns nil if function f returns nil.
//
// Note: Do not commit or roll back the transaction in function f,
// as it is automatically handled by this function.
func (dao *OrderDao) Transaction(ctx context.Context, f func(ctx context.Context, tx gdb.TX) error) (err error) {
	return dao.Ctx(ctx).Transaction(ctx, f)
}
