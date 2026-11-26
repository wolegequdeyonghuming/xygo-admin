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
	"errors"
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/encoding/gjson"
	"github.com/gogf/gf/v2/os/gtime"
	"github.com/gogf/gf/v2/util/gconv"

	"xygo/internal/consts"
	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/library/contexts"
	"xygo/internal/model/entity"
	"xygo/internal/model/input/orderin"
)

// currentRole 当前用户角色
func currentRole(ctx context.Context) string {
	return contexts.GetRoleKey(ctx)
}

// currentUserId 当前用户 ID
func currentUserId(ctx context.Context) int64 {
	return int64(contexts.GetUserId(ctx))
}

// currentUserName 当前用户姓名
func currentUserName(ctx context.Context) string {
	user := contexts.GetUser(ctx)
	if user == nil {
		return ""
	}
	if user.Nickname != "" {
		return user.Nickname
	}
	if user.Username != "" {
		return user.Username
	}
	return strconv.FormatInt(int64(user.Id), 10)
}

// permDenied 统一的无权限错误
func permDenied(msg string) error {
	if msg == "" {
		msg = "没有权限执行该操作"
	}
	return gerror.New(msg)
}

// loadOrderForUpdate 事务内加载订单并加锁
func loadOrderForUpdate(ctx context.Context, id int64, tx gdb.TX) (*entity.Order, error) {
	var order *entity.Order
	if err := tx.Model(dao.Order.Table()).Ctx(ctx).Where("id", id).Where("is_deleted", 0).LockUpdate().Scan(&order); err != nil {
		return nil, err
	}
	if order == nil || order.Id == 0 {
		return nil, gerror.New("订单不存在")
	}
	return order, nil
}

// ownerMatches 判断当前用户是否为该动作的责任人
func ownerMatches(role string, userId int64, action string, order *entity.Order) bool {
	if IsAdminRole(role) {
		return true
	}
	switch action {
	case of.ActionAppoint, of.ActionVisit, of.ActionVisitUpdate:
		return order.AgentId == userId
	case of.ActionHandleClose, of.ActionHandleFollow, of.ActionHandleReschedule, of.ActionReopen, of.ActionArchiveChange:
		return order.TelemarketerId == userId
	}
	return true
}

// writeFlow 写流程流水
func writeFlow(ctx context.Context, tx gdb.TX, flow g.Map) error {
	flow["id"] = gtime.TimestampNano()
	flow["created_at"] = time.Now().Unix()
	model := dao.OrderFlow.Ctx(ctx)
	if tx != nil {
		model = tx.Model(dao.OrderFlow.Table()).Ctx(ctx)
	}
	_, err := model.Data(flow).Insert()
	return err
}

// buildFlow 组装流水数据
func buildFlow(orderId int64, action string, from, to int, role string, userId int64, ownerId int64, target int64, remark string, payload g.Map) g.Map {
	data := g.Map{
		"order_id":       orderId,
		"action":         action,
		"from_status":    from,
		"to_status":      to,
		"operator_id":    userId,
		"operator_role":  role,
		"operator_name":  "",
		"owner_id":       ownerId,
		"target_user_id": target,
		"remark":         remark,
	}
	if payload != nil {
		data["payload"] = marshPayload(payload)
	}
	return data
}

func marshPayload(payload g.Map) string {
	if len(payload) == 0 {
		return ""
	}
	raw, err := gjson.Marshal(payload)
	if err != nil {
		return ""
	}
	return string(raw)
}

// clearWhenBackToDispatch 回到待派单时清空当前归属与快照
func clearWhenBackToDispatch(fields g.Map) g.Map {
	fields["agent_id"] = nil
	fields["handler_id"] = 0
	fields["appoint_result"] = nil
	fields["appoint_time"] = nil
	fields["appoint_desc"] = ""
	fields["visit_result"] = nil
	fields["visit_date"] = nil
	fields["visit_fail_reason"] = ""
	return fields
}

// transitReq 流转请求
type transitReq struct {
	OrderId      int64
	Action       string
	Result       int
	Fields       g.Map
	Payload      g.Map
	Remark       string
	TargetUserId int64
	// 允许管理员以外的角色执行（默认按配置判权）
	SkipPerm bool
}

// transit 统一流转：校验权限、归属、状态机，更新主表并写流水
func (s *sOrder) transit(ctx context.Context, req *transitReq) error {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	userName := currentUserName(ctx)

	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}

	_, ok := SpecOf(req.Action)
	if !ok {
		return gerror.Newf("未知的订单动作：%s", req.Action)
	}
	if !req.SkipPerm {
		permKey := specPerm(req.Action)
		if !cfg.CanDo(role, permKey) {
			return permDenied("当前角色没有该操作的权限")
		}
	}

	var fromStatus, toStatus int
	err = dao.Order.Transaction(ctx, func(ctx context.Context, tx gdb.TX) error {
		order, err := loadOrderForUpdate(ctx, req.OrderId, tx)
		if err != nil {
			return err
		}

		// 数据可见性
		if !cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId) {
			return gerror.New("订单不存在或无权查看")
		}
		// 归属校验
		if !ownerMatches(role, userId, req.Action, order) {
			return permDenied("该订单不在你的处理范围内")
		}
		// 改派前置：尚未填写预约
		if req.Action == of.ActionReassign {
			count, err := tx.Model(dao.OrderFlow.Table()).Ctx(ctx).Where("order_id", order.Id).Where("action", of.ActionAppoint).Count()
			if err != nil {
				return err
			}
			if count > 0 {
				return gerror.New("收单员已填写预约，不能再改派")
			}
		}

		fromStatus = order.OrderStatus
		toStatus, err = ValidateTransition(req.Action, order.OrderStatus, req.Result)
		if err != nil {
			return err
		}

		fields := g.Map{}
		for k, v := range req.Fields {
			fields[k] = v
		}
		if IsBackToDispatch(toStatus) && order.OrderStatus != toStatus {
			fields = clearWhenBackToDispatch(fields)
		}
		fields["order_status"] = toStatus
		fields["last_action_at"] = time.Now().Unix()
		fields["last_action_by"] = userId
		fields["updated_at"] = time.Now().Unix()

		result, err := tx.Model(dao.Order.Table()).Ctx(ctx).
			Where("id", order.Id).
			Where("order_status", order.OrderStatus).
			Data(fields).Update()
		if err != nil {
			return err
		}
		affected, _ := result.RowsAffected()
		if affected == 0 {
			return gerror.New("订单状态已变化，请刷新后重试")
		}

		flow := buildFlow(order.Id, req.Action, order.OrderStatus, toStatus, role, userId, orderOwnerOf(req.Action, order), req.TargetUserId, req.Remark, req.Payload)
		flow["operator_name"] = userName
		if err := writeFlow(ctx, tx, flow); err != nil {
			return err
		}
		return nil
	})
	if err != nil {
		return err
	}
	// 事务提交后发送通知
	var updated *entity.Order
	if one, loadErr := dao.Order.Ctx(ctx).Where("id", req.OrderId).One(); loadErr == nil && one != nil {
		var o entity.Order
		if one.Struct(&o) == nil {
			updated = &o
		}
	}
	if updated != nil {
		go notifyAction(context.Background(), req.Action, updated, fromStatus, toStatus, req.Remark)
	}
	return nil
}

// orderOwnerOf 取该动作的责任人
func orderOwnerOf(action string, order *entity.Order) int64 {
	switch action {
	case of.ActionAppoint, of.ActionVisit, of.ActionVisitUpdate:
		return order.AgentId
	case of.ActionHandleClose, of.ActionHandleFollow, of.ActionHandleReschedule, of.ActionReopen, of.ActionArchiveChange:
		return order.TelemarketerId
	}
	return order.TelemarketerId
}

// specPerm 取动作对应权限键
func specPerm(action string) string {
	spec, _ := SpecOf(action)
	return spec.Perm
}

// RecordSave 录单保存：Id 为空则新建
func (s *sOrder) RecordSave(ctx context.Context, in *orderin.RecordSaveInp) (int64, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)

	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return 0, err
	}
	if !cfg.CanDo(role, of.PermRecord) {
		return 0, permDenied("当前角色没有录单权限")
	}

	fields := g.Map{
		"schedule_date":       in.ScheduleDate,
		"customer_name":       in.CustomerName,
		"available_time_desc": in.AvailableTimeDesc,
		"area":                in.Area,
		"install_address":     in.InstallAddress,
		"contact_phone":       in.ContactPhone,
		"business_type":       in.BusinessType,
		"expiry_date":         in.ExpiryDate,
		"primary_tel_no":      in.PrimaryTelNo,
		"remark":              in.Remark,
	}

	if in.Id > 0 {
		return in.Id, s.transit(ctx, &transitReq{
			OrderId: in.Id,
			Action:  of.ActionRecordUpdate,
			Fields:  fields,
			Payload: fields,
		})
	}

	// 新建订单
	id := gtime.TimestampNano()
	now := time.Now().Unix()
	data := g.Map{
		"id":                id,
		"order_status":      of.StatusPendingDispatch,
		"telemarketer_id":   userId,
		"handler_id":        0,
		"created_by":        userId,
		"is_deleted":        0,
		"created_at":        now,
		"updated_at":        now,
		"last_action_at":    now,
		"last_action_by":    userId,
	}
	for k, v := range fields {
		data[k] = v
	}

	for attempt := 0; attempt < 5; attempt++ {
		if attempt == 0 {
			data["order_no"] = genOrderNoFast()
		} else {
			orderNo, genErr := genOrderNo(ctx)
			if genErr != nil {
				return 0, genErr
			}
			data["order_no"] = orderNo
		}
		_, insertErr := dao.Order.Ctx(ctx).Data(data).Insert()
		if insertErr == nil {
			break
		}
		if !isDuplicateEntry(insertErr) {
			return 0, insertErr
		}
		if attempt == 4 {
			return 0, gerror.New("创建订单失败：订单编号冲突")
		}
	}

	flow := buildFlow(id, of.ActionRecordCreate, 0, of.StatusPendingDispatch, role, userId, userId, 0, "", fields)
	flow["operator_name"] = currentUserName(ctx)
	if err := writeFlow(ctx, nil, flow); err != nil {
		return 0, err
	}
	return id, nil
}

// Dispatch 派单
func (s *sOrder) Dispatch(ctx context.Context, in *orderin.DispatchInp) error {
	userId := currentUserId(ctx)
	fields := g.Map{
		"agent_id":      in.AgentId,
		"dispatcher_id": userId,
		"handler_id":    in.AgentId,
		"appoint_result": nil,
	}
	return s.transit(ctx, &transitReq{
		OrderId:      in.Id,
		Action:       of.ActionDispatch,
		Fields:       fields,
		Payload:      g.Map{"收单员": userNameById(ctx, in.AgentId)},
		Remark:       in.Remark,
		TargetUserId: in.AgentId,
	})
}

// Reassign 改派
func (s *sOrder) Reassign(ctx context.Context, in *orderin.ReassignInp) error {
	userId := currentUserId(ctx)
	fields := g.Map{
		"agent_id":      in.AgentId,
		"dispatcher_id": userId,
		"handler_id":    in.AgentId,
	}
	return s.transit(ctx, &transitReq{
		OrderId:      in.Id,
		Action:       of.ActionReassign,
		Fields:       fields,
		Payload:      g.Map{"收单员": userNameById(ctx, in.AgentId)},
		Remark:       in.Remark,
		TargetUserId: in.AgentId,
	})
}

// Appoint 预约：0 暂存，1 成功，2 失败
func (s *sOrder) Appoint(ctx context.Context, in *orderin.AppointInp) error {
	if in.Result != 1 && in.Result != 2 {
		return gerror.New("请选择预约结果")
	}
	if in.Result == 1 && in.AppointTime == nil {
		return gerror.New("预约成功需要填写预约上门时间")
	}
	if in.Result == 2 && strings.TrimSpace(in.AppointDesc) == "" {
		return gerror.New("预约失败需要填写情况说明")
	}
	fields := g.Map{
		"appoint_result": in.Result,
		"appoint_time":   in.AppointTime,
		"appoint_desc":   in.AppointDesc,
		"has_appoint":    1,
	}
	return s.transit(ctx, &transitReq{
		OrderId: in.Id,
		Action:  of.ActionAppoint,
		Result:  in.Result,
		Fields:  fields,
		Payload: fields,
	})
}

// Visit 上门：0 暂存，1 成交，2 未成交
func (s *sOrder) Visit(ctx context.Context, in *orderin.VisitInp) error {
	if in.Result != 1 && in.Result != 2 {
		return gerror.New("请选择上门结果")
	}
	if in.Result == 2 && strings.TrimSpace(in.VisitFailReason) == "" {
		return gerror.New("上门未成交需要填写原因")
	}
	fields := g.Map{
		"visit_result":        in.Result,
		"visit_date":          in.VisitDate,
		"visit_fail_reason":   in.VisitFailReason,
		"dealt_business_type": in.DealtBusinessType,
		"porting_status":      in.PortingStatus,
		"customer_real_name":  in.CustomerRealName,
		"customer_id_number":  in.CustomerIdNumber,
		"new_phone_no":        in.NewPhoneNo,
		"device_serial":       in.DeviceSerial,
		"broadband_account":   in.BroadbandAccount,
		"agency_no":           in.AgencyNo,
		"is_new":              in.IsNew,
		"attachment_id":       in.AttachmentId,
	}
	if in.PaidAmount != nil {
		fields["paid_amount"] = *in.PaidAmount
	}
	if in.IsRuralOrder != nil {
		fields["is_rural_order"] = *in.IsRuralOrder
	}
	if in.IsCompleted != nil {
		fields["is_completed"] = *in.IsCompleted
	}
	if in.SubsidyAmount != nil {
		fields["subsidy_amount"] = *in.SubsidyAmount
	}
	action := of.ActionVisit
	if in.Update {
		action = of.ActionVisitUpdate
	}
	return s.transit(ctx, &transitReq{
		OrderId: in.Id,
		Action:  action,
		Result:  in.Result,
		Fields:  fields,
		Payload: fields,
	})
}

// Handle 话务处理：close 未成交、follow 待跟进、reschedule 二次排单
func (s *sOrder) Handle(ctx context.Context, in *orderin.HandleInp) error {
	fields := g.Map{
		"archive_reason": in.ArchiveReason,
		"archive_remark": in.ArchiveRemark,
	}
	payload := g.Map{"outcome": in.Outcome, "archive_reason": in.ArchiveReason, "archive_remark": in.ArchiveRemark}

	action := of.ActionHandleClose
	switch in.Outcome {
	case "close":
		action = of.ActionHandleClose
	case "follow":
		action = of.ActionHandleFollow
	case "reschedule":
		action = of.ActionHandleReschedule
		recordFields := g.Map{}
		if in.ScheduleDate != nil {
			recordFields["schedule_date"] = in.ScheduleDate
		}
		if in.CustomerName != "" {
			recordFields["customer_name"] = in.CustomerName
		}
		if in.AvailableTimeDesc != "" {
			recordFields["available_time_desc"] = in.AvailableTimeDesc
		}
		if in.Area > 0 {
			recordFields["area"] = in.Area
		}
		if in.InstallAddress != "" {
			recordFields["install_address"] = in.InstallAddress
		}
		if in.ContactPhone != "" {
			recordFields["contact_phone"] = in.ContactPhone
		}
		if in.BusinessType != "" {
			recordFields["business_type"] = in.BusinessType
		}
		if in.ExpiryDate != "" {
			recordFields["expiry_date"] = in.ExpiryDate
		}
		if in.PrimaryTelNo != "" {
			recordFields["primary_tel_no"] = in.PrimaryTelNo
		}
		for k, v := range recordFields {
			fields[k] = v
			payload[k] = v
		}
	}
	return s.transit(ctx, &transitReq{
		OrderId: in.Id,
		Action:  action,
		Fields:  fields,
		Payload: payload,
		Remark:  in.ArchiveRemark,
	})
}

// Reopen 激活
func (s *sOrder) Reopen(ctx context.Context, in *orderin.SimpleIdInp) error {
	return s.transit(ctx, &transitReq{
		OrderId: in.Id,
		Action:  of.ActionReopen,
		Remark:  in.Remark,
	})
}

// ArchiveChange 待跟进与未成交互转
func (s *sOrder) ArchiveChange(ctx context.Context, in *orderin.ArchiveChangeInp) error {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermArchiveChange) {
		return permDenied("当前角色没有状态互转权限")
	}
	return dao.Order.Transaction(ctx, func(ctx context.Context, tx gdb.TX) error {
		order, err := loadOrderForUpdate(ctx, in.Id, tx)
		if err != nil {
			return err
		}
		if !cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId) {
			return gerror.New("订单不存在或无权查看")
		}
		if !IsAdminRole(role) && order.TelemarketerId != userId {
			return permDenied("该订单不在你的处理范围内")
		}
		from := order.OrderStatus
		if from != of.StatusPendingFollow && from != of.StatusClosed {
			return gerror.New("只有待跟进与未成交的订单可以互转")
		}
		if in.ToStatus == from {
			return gerror.New("目标状态与当前状态相同")
		}
		_, err = tx.Model(dao.Order.Table()).Ctx(ctx).Where("id", order.Id).Where("order_status", from).Data(g.Map{
			"order_status":  in.ToStatus,
			"updated_at":    time.Now().Unix(),
			"last_action_at": time.Now().Unix(),
			"last_action_by": userId,
		}).Update()
		if err != nil {
			return err
		}
		flow := buildFlow(order.Id, of.ActionArchiveChange, from, in.ToStatus, role, userId, order.TelemarketerId, 0, in.Remark, nil)
		flow["operator_name"] = currentUserName(ctx)
		return writeFlow(ctx, tx, flow)
	})
}

// Delete 逻辑删除
func (s *sOrder) Delete(ctx context.Context, in *orderin.SimpleIdInp) error {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermDelete) {
		return permDenied("当前角色没有删除权限")
	}
	return dao.Order.Transaction(ctx, func(ctx context.Context, tx gdb.TX) error {
		order, err := loadOrderForUpdate(ctx, in.Id, tx)
		if err != nil {
			return err
		}
		if !cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId) {
			return gerror.New("订单不存在或无权查看")
		}
		if !IsAdminRole(role) {
			// 话务员只能删自己录的、且未派单的单
			if order.TelemarketerId != userId || order.OrderStatus != of.StatusPendingDispatch {
				return permDenied("只能删除自己录入且尚未派单的订单")
			}
		}
		_, err = tx.Model(dao.Order.Table()).Ctx(ctx).Where("id", order.Id).Data(g.Map{
			"is_deleted":     1,
			"updated_at":     time.Now().Unix(),
			"last_action_at": time.Now().Unix(),
			"last_action_by": userId,
		}).Update()
		if err != nil {
			return err
		}
		flow := buildFlow(order.Id, of.ActionDelete, order.OrderStatus, order.OrderStatus, role, userId, order.TelemarketerId, 0, in.Remark, nil)
		flow["operator_name"] = currentUserName(ctx)
		return writeFlow(ctx, tx, flow)
	})
}

// AdminSave 管理员修改：全字段与状态
func (s *sOrder) AdminSave(ctx context.Context, in *orderin.AdminSaveInp) error {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermAdminEdit) {
		return permDenied("当前角色没有修改权限")
	}
	if _, ok := of.StatusNameMap[in.OrderStatus]; !ok {
		return gerror.New("订单状态不正确")
	}

	return dao.Order.Transaction(ctx, func(ctx context.Context, tx gdb.TX) error {
		order, err := loadOrderForUpdate(ctx, in.Id, tx)
		if err != nil {
			return err
		}
		if !cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId) {
			return gerror.New("订单不存在或无权查看")
		}
		fields := g.Map{
			"order_status":        in.OrderStatus,
			"schedule_date":       in.ScheduleDate,
			"customer_name":       in.CustomerName,
			"available_time_desc": in.AvailableTimeDesc,
			"area":                in.Area,
			"install_address":     in.InstallAddress,
			"contact_phone":       in.ContactPhone,
			"business_type":       in.BusinessType,
			"expiry_date":         in.ExpiryDate,
			"primary_tel_no":      in.PrimaryTelNo,
			"telemarketer_id":     in.TelemarketerId,
			"dispatcher_id":       in.DispatcherId,
			"agent_id":            in.AgentId,
			"handler_id":          in.HandlerId,
			"appoint_result":      in.AppointResult,
			"appoint_time":        in.AppointTime,
			"appoint_desc":        in.AppointDesc,
			"visit_result":        in.VisitResult,
			"visit_date":          in.VisitDate,
			"visit_fail_reason":   in.VisitFailReason,
			"dealt_business_type": in.DealtBusinessType,
			"porting_status":      in.PortingStatus,
			"customer_real_name":  in.CustomerRealName,
			"customer_id_number":  in.CustomerIdNumber,
			"new_phone_no":        in.NewPhoneNo,
			"device_serial":       in.DeviceSerial,
			"broadband_account":   in.BroadbandAccount,
			"agency_no":           in.AgencyNo,
			"is_new":              in.IsNew,
			"attachment_id":       in.AttachmentId,
			"archive_reason":      in.ArchiveReason,
			"archive_remark":      in.ArchiveRemark,
			"remark":              in.Remark,
			"updated_at":          time.Now().Unix(),
			"last_action_at":      time.Now().Unix(),
			"last_action_by":      userId,
		}
		if in.PaidAmount != nil {
			fields["paid_amount"] = *in.PaidAmount
		}
		if in.IsRuralOrder != nil {
			fields["is_rural_order"] = *in.IsRuralOrder
		}
		if in.IsCompleted != nil {
			fields["is_completed"] = *in.IsCompleted
		}
		if in.SubsidyAmount != nil {
			fields["subsidy_amount"] = *in.SubsidyAmount
			}

		// 目标为待派单时清空当前归属与快照
		if in.OrderStatus == of.StatusPendingDispatch && order.OrderStatus != of.StatusPendingDispatch {
			fields = clearWhenBackToDispatch(fields)
			fields["agent_id"] = in.AgentId
		}

		if _, err = tx.Model(dao.Order.Table()).Ctx(ctx).Where("id", order.Id).Data(fields).Update(); err != nil {
			return err
		}
		diff := adminDiff(order, fields, in.OrderStatus)
		flow := buildFlow(order.Id, of.ActionAdminEdit, order.OrderStatus, in.OrderStatus, role, userId, order.TelemarketerId, 0, "", diff)
		flow["operator_name"] = currentUserName(ctx)
		return writeFlow(ctx, tx, flow)
	})
}

// genOrderNoFast 按毫秒尾数生成候选编号，绝大多数情况不用查库
func genOrderNoFast() string {
	date := time.Now().Format("20060102")
	seq := time.Now().UnixNano() / int64(time.Millisecond) % 10000
	return fmt.Sprintf("%s%04d", date, seq)
}

// genOrderNo 按库里当日最大编号顺延，撞号时兜底
func genOrderNo(ctx context.Context) (string, error) {
	date := time.Now().Format("20060102")
	one, err := g.DB().GetOne(ctx, "SELECT MAX(order_no) AS no FROM "+dao.Order.Table()+" WHERE order_no LIKE ?", date+"%")
	if err != nil {
		return "", err
	}
	lastNo := ""
	if one != nil {
		lastNo = one["no"].String()
	}
	seq := 1
	if len(lastNo) == len(date)+4 {
		if v, convErr := strconv.Atoi(lastNo[len(date):]); convErr == nil {
			seq = v + 1
		}
	}
	if seq > 9999 {
		return "", gerror.New("当日订单编号序号已用尽")
	}
	return fmt.Sprintf("%s%04d", date, seq), nil
}

// isDuplicateEntry 判断唯一索引冲突
func isDuplicateEntry(err error) bool {
	if err == nil {
		return false
	}
	return strings.Contains(err.Error(), "Duplicate entry") || strings.Contains(err.Error(), "duplicate key")
}

var (
	_ = gconv.Int
	_ = errors.New
	_ = consts.RoleAdmin
)
// adminDiff 计算管理员修改前后差异，中文键名
func adminDiff(before *entity.Order, fields g.Map, toStatus int) g.Map {
	diff := g.Map{}
	label := map[string]string{
		"order_status":        "订单状态",
		"customer_name":       "客户姓名",
		"contact_phone":       "联系电话",
		"appoint_result":      "预约结果",
		"appoint_time":        "预约上门时间",
		"appoint_desc":        "预约情况",
		"visit_result":        "上门结果",
		"visit_date":          "上门日期",
		"visit_fail_reason":   "未成交原因",
		"archive_reason":      "原因",
		"archive_remark":      "备注",
		"install_address":     "安装地址",
		"dealt_business_type": "成交业务",
		"broadband_account":   "宽带账号",
		"customer_real_name":  "客户实际姓名",
		"customer_id_number":  "身份证号",
		"paid_amount":         "实缴额度",
		"subsidy_amount":      "话补",
		"agency_no":           "工号",
		"new_phone_no":        "新开号码",
		"device_serial":       "终端串码",
		"is_completed":        "是否完工",
		"is_rural_order":      "是否乡下单",
		"is_new":              "是否纯新增",
		"schedule_date":       "排单日期",
		"available_time_desc": "可联系时间",
		"expiry_date":         "到期时间",
		"primary_tel_no":      "主卡号码",
		"business_type":       "预约业务",
		"remark":              "备注",
	}
	getOld := func(key string) any {
		switch key {
		case "order_status":
			return of.StatusNameMap[before.OrderStatus]
		case "appoint_result":
			return map[int]string{1: "成功", 2: "失败"}[before.AppointResult]
		case "visit_result":
			return map[int]string{1: "成交", 2: "未成交"}[before.VisitResult]
		case "is_completed":
			return map[int]string{1: "已完工", 0: "未完工"}[before.IsCompleted]
		case "is_rural_order":
			return map[int]string{1: "是", 0: "否"}[before.IsRuralOrder]
		case "customer_name":
			return before.CustomerName
		case "contact_phone":
			return before.ContactPhone
		case "install_address":
			return before.InstallAddress
		case "appoint_time":
			return before.AppointTime
		case "appoint_desc":
			return before.AppointDesc
		case "visit_fail_reason":
			return before.VisitFailReason
		case "visit_date":
			return before.VisitDate
		case "dealt_business_type":
			return before.DealtBusinessType
		case "archive_reason":
			return before.ArchiveReason
		case "archive_remark":
			return before.ArchiveRemark
		}
		return ""
	}
	for key, val := range fields {
		if key == "updated_at" || key == "last_action_at" || key == "last_action_by" || key == "order_status" && toStatus == before.OrderStatus {
			continue
		}
		lb := label[key]
		if lb == "" {
			continue
		}
		old := getOld(key)
		if old == nil || old == "" {
			old = "-"
		}
		if key == "order_status" {
			old = of.StatusNameMap[before.OrderStatus]
			if old == "" {
				old = "-"
			}
			newVal := of.StatusNameMap[toStatus]
			if newVal == "" {
				newVal = "-"
			}
			diff[lb] = fmt.Sprintf("%s → %s", old, newVal)
			continue
		}
		newVal := ""
		if v, ok := val.(string); ok {
			newVal = v
		} else if v, ok := val.(int); ok {
			newVal = intLabel(key, v)
			if newVal == "" {
				newVal = fmt.Sprintf("%d", v)
			}
		} else if v, ok := val.(*int); ok && v != nil {
			newVal = fmt.Sprintf("%d", *v)
		} else if v, ok := val.(*gtime.Time); ok && v != nil {
			newVal = v.Format("Y-m-d H:i:s")
		} else if v, ok := val.(float64); ok {
			newVal = fmt.Sprintf("%v", v)
		}
		if newVal == "" {
			continue
		}
		diff[lb] = fmt.Sprintf("%v → %v", old, newVal)
	}
	return diff
}
// intLabel int 字段的中文
func intLabel(key string, v int) string {
	switch key {
	case "appoint_result":
		return map[int]string{1: "成功", 2: "失败"}[v]
	case "visit_result":
		return map[int]string{1: "成交", 2: "未成交"}[v]
	case "is_completed":
		return map[int]string{1: "已完工", 0: "未完工"}[v]
	case "is_rural_order":
		return map[int]string{1: "是", 0: "否"}[v]
	}
	return ""
}
