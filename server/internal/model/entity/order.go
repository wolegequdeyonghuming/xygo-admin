// =================================================================================
// Code generated and maintained by GoFrame CLI tool. DO NOT EDIT.
// =================================================================================

package entity

import (
	"github.com/gogf/gf/v2/os/gtime"
)

// Order is the golang structure for table order.
type Order struct {
	Id                int64       `json:"id"                orm:"id"                  description:"主键（时间戳）"`                                     // 主键（时间戳）
	OrderNo           string      `json:"orderNo"           orm:"order_no"            description:"订单编号"`                                        // 订单编号
	OrderStatus       int         `json:"orderStatus"       orm:"order_status"        description:"10待派单 20待预约 30待上门 40待话务处理 50待跟进 60未成交 90已完成"` // 10待派单 20待预约 30待上门 40待话务处理 50待跟进 60未成交 90已完成
	TelemarketerId    int64       `json:"telemarketerId"    orm:"telemarketer_id"     description:"录单话务员"`                                       // 录单话务员
	DispatcherId      int64       `json:"dispatcherId"      orm:"dispatcher_id"       description:"最近派单员"`                                       // 最近派单员
	AgentId           int64       `json:"agentId"           orm:"agent_id"            description:"当前收单员，回 10 时清空"`                              // 当前收单员，回 10 时清空
	HandlerId         int64       `json:"handlerId"         orm:"handler_id"          description:"当前责任人，0为角色池（派单员）"`                            // 当前责任人，0为角色池（派单员）
	ScheduleDate      *gtime.Time `json:"scheduleDate"      orm:"schedule_date"       description:"排单日期"`                                        // 排单日期
	CustomerName      string      `json:"customerName"      orm:"customer_name"       description:"客户姓名"`                                        // 客户姓名
	AvailableTimeDesc string      `json:"availableTimeDesc" orm:"available_time_desc" description:"可联系时间"`                                       // 可联系时间
	Area              int         `json:"area"              orm:"area"                description:"区县（字典 area）"`                                 // 区县（字典 area）
	InstallAddress    string      `json:"installAddress"    orm:"install_address"     description:"安装地址"`                                        // 安装地址
	ContactPhone      string      `json:"contactPhone"      orm:"contact_phone"       description:"联系电话"`                                        // 联系电话
	BusinessType      string      `json:"businessType"      orm:"business_type"       description:"预约业务"`                                        // 预约业务
	ExpiryDate        string      `json:"expiryDate"        orm:"expiry_date"         description:"到期时间"`                                        // 到期时间
	PrimaryTelNo      string      `json:"primaryTelNo"      orm:"primary_tel_no"      description:"主卡号码"`                                        // 主卡号码
	AppointResult     int         `json:"appointResult"     orm:"appoint_result"      description:"预约结果 1成功 2失败"`                                // 预约结果 1成功 2失败
	AppointTime       *gtime.Time `json:"appointTime"       orm:"appoint_time"        description:"预约上门时间"`                                      // 预约上门时间
	AppointDesc       string      `json:"appointDesc"       orm:"appoint_desc"        description:"预约情况"`                                        // 预约情况
	VisitResult       int         `json:"visitResult"       orm:"visit_result"        description:"上门结果 1成交 2未成交"`                               // 上门结果 1成交 2未成交
	VisitDate         *gtime.Time `json:"visitDate"         orm:"visit_date"          description:"上门日期"`                                        // 上门日期
	VisitFailReason   string      `json:"visitFailReason"   orm:"visit_fail_reason"   description:"上门未成交原因"`                                     // 上门未成交原因
	DealtBusinessType string      `json:"dealtBusinessType" orm:"dealt_business_type" description:"成交业务"`                                        // 成交业务
	PortingStatus     string      `json:"portingStatus"     orm:"porting_status"      description:"携转情况"`                                        // 携转情况
	CustomerRealName  string      `json:"customerRealName"  orm:"customer_real_name"  description:"客户实际姓名"`                                      // 客户实际姓名
	CustomerIdNumber  string      `json:"customerIdNumber"  orm:"customer_id_number"  description:"客户身份证号"`                                      // 客户身份证号
	PaidAmount        float64     `json:"paidAmount"        orm:"paid_amount"         description:"实缴额度（元）"`                                     // 实缴额度（元）
	IsRuralOrder      int         `json:"isRuralOrder"      orm:"is_rural_order"      description:"是否乡下单"`                                       // 是否乡下单
	NewPhoneNo        string      `json:"newPhoneNo"        orm:"new_phone_no"        description:"新开号码"`                                        // 新开号码
	DeviceSerial      string      `json:"deviceSerial"      orm:"device_serial"       description:"终端串码"`                                        // 终端串码
	BroadbandAccount  string      `json:"broadbandAccount"  orm:"broadband_account"   description:"宽带账号"`                                        // 宽带账号
	IsCompleted       int         `json:"isCompleted"       orm:"is_completed"        description:"是否完工"`                                        // 是否完工
	SubsidyAmount     float64     `json:"subsidyAmount"     orm:"subsidy_amount"      description:"话补"`                                          // 话补
	AgencyNo          string      `json:"agencyNo"          orm:"agency_no"           description:"工号"`                                          // 工号
	IsNew             string      `json:"isNew"             orm:"is_new"              description:"是否纯新增"`                                       // 是否纯新增
	AttachmentId      string      `json:"attachmentId"      orm:"attachment_id"       description:"附件ID（逗号分隔）"`                                  // 附件ID（逗号分隔）
	ArchiveReason     string      `json:"archiveReason"     orm:"archive_reason"      description:"未成交或待跟进原因"`                                   // 未成交或待跟进原因
	ArchiveRemark     string      `json:"archiveRemark"     orm:"archive_remark"      description:"处理备注"`                                        // 处理备注
	LastActionAt      int64       `json:"lastActionAt"      orm:"last_action_at"      description:"最后操作时间"`                                      // 最后操作时间
	LastActionBy      int64       `json:"lastActionBy"      orm:"last_action_by"      description:"最后操作人"`                                       // 最后操作人
	CreatedBy         int64       `json:"createdBy"         orm:"created_by"          description:"创建人"`                                         // 创建人
	CreatedAt         int64       `json:"createdAt"         orm:"created_at"          description:"创建时间"`                                        // 创建时间
	UpdatedAt         int64       `json:"updatedAt"         orm:"updated_at"          description:"更新时间"`                                        // 更新时间
	IsDeleted         int         `json:"isDeleted"         orm:"is_deleted"          description:"是否删除"`                                        // 是否删除
	Remark            string      `json:"remark"            orm:"remark"              description:"备注"`                                          // 备注
	HasAppoint        int         `json:"hasAppoint"        orm:"has_appoint"         description:"是否已填预约"`                                      // 是否已填预约
}
