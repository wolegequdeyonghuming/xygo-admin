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
	"github.com/gogf/gf/v2/encoding/gjson"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/net/ghttp"
	"github.com/gogf/gf/v2/os/gfile"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	"xygo/internal/model/input/form"
	in "xygo/internal/model/input/orderin"
)

// orderListModel 订单联查：话务员、收单员、派单员、区域字典、预约标记
func orderListModel(ctx context.Context) *gdb.Model {
	flowAppointed := "(SELECT DISTINCT order_id FROM " + dao.OrderFlow.Table() + " WHERE action = 'appoint')"
	dispatcherNames := "(SELECT GROUP_CONCAT(COALESCE(NULLIF(u2.real_name, ''), u2.nickname, u2.username) ORDER BY u2.id SEPARATOR '、') AS names " +
		"FROM " + dao.AdminUser.Table() + " u2 " +
		"JOIN " + dao.AdminUserRole.Table() + " aur2 ON aur2.user_id = u2.id " +
		"JOIN " + dao.AdminRole.Table() + " r2 ON r2.id = aur2.role_id " +
		"WHERE r2.key = 'dispatcher' AND r2.status = 1 AND u2.status = 1)"
	return dao.Order.Ctx(ctx).As("t").
		LeftJoin(dao.AdminUser.Table()+" tele", "tele.id = t.telemarketer_id").
		LeftJoin(dao.AdminUser.Table()+" ag", "ag.id = t.agent_id").
		LeftJoin(dao.AdminUser.Table()+" disp", "disp.id = t.dispatcher_id").
		LeftJoin(dao.SysDictType.Table()+" dt", "dt.type = 'area'").
		LeftJoin(dao.SysDictData.Table()+" dd", "dd.dict_type_id = dt.id AND dd.value = CAST(t.area AS CHAR)").
		LeftJoin(flowAppointed+" app", "app.order_id = t.id").
		LeftJoin(dispatcherNames+" dn", "1 = 1")
}

// orderListFields 联查字段
func orderListFields() string {
	return "t.*, " +
		"COALESCE(NULLIF(tele.real_name, ''), tele.nickname, tele.username, '') AS telemarketer_name, " +
		"COALESCE(NULLIF(ag.real_name, ''), ag.nickname, ag.username, '') AS agent_name, " +
		"COALESCE(NULLIF(disp.real_name, ''), disp.nickname, disp.username, '') AS dispatcher_name, " +
		"IFNULL(dd.label, '') AS area_label, " +
		"CASE WHEN app.order_id IS NULL THEN 0 ELSE 1 END AS appoint_flag, " +
		"IFNULL(dn.names, '') AS dispatcher_names"
}

type listRow struct {
	entity.Order
	TelemarketerName string `json:"telemarketer_name"`
	AgentName        string `json:"agent_name"`
	DispatcherName   string `json:"dispatcher_name"`
	AreaLabel        string `json:"area_label"`
	AppointFlag      int    `json:"appoint_flag"`
	DispatcherNames  string `json:"dispatcher_names"`
}

type listFilter struct {
	Statuses          []int
	Keyword           string
	CustomerName      string
	ContactPhone      string
	Area              *int
	BusinessType      string
	InstallAddress    string
	ScheduleDateStart string
	ScheduleDateEnd   string
	VisitDateStart    string
	VisitDateEnd      string
	CreatedDateStart  string
	CreatedDateEnd    string
	OnlyMine          bool
	AgentId           int64
	TelemarketerId    int64
	OrderNo           string
	HasAgent          bool
	LastActionStart   string
	LastActionEnd     string
}

func buildFilter(in2 *in.ListInp) listFilter {
	return listFilter{
		Statuses:          ParseStatusFilter(in2.Statuses),
		Keyword:           in2.Keyword,
		CustomerName:      in2.CustomerName,
		ContactPhone:      in2.ContactPhone,
		Area:              in2.Area,
		BusinessType:      in2.BusinessType,
		InstallAddress:    in2.InstallAddress,
		ScheduleDateStart: in2.ScheduleDateStart,
		ScheduleDateEnd:   in2.ScheduleDateEnd,
		VisitDateStart:    in2.VisitDateStart,
		VisitDateEnd:      in2.VisitDateEnd,
		CreatedDateStart:  in2.CreatedDateStart,
		CreatedDateEnd:    in2.CreatedDateEnd,
		OrderNo:           in2.OrderNo,
		OnlyMine:          in2.OnlyMine,
		HasAgent:          in2.HasAgent,
		LastActionStart:   in2.LastActionStart,
		LastActionEnd:     in2.LastActionEnd,
		AgentId:           in2.AgentId,
		TelemarketerId:    in2.TelemarketerId,
	}
}

func applyFilter(model *gdb.Model, f listFilter, role string, userId int64) *gdb.Model {
	if len(f.Statuses) > 0 {
		model = model.WhereIn("t.order_status", f.Statuses)
	}
	if f.Keyword != "" {
		kw := "%" + f.Keyword + "%"
		model = model.Where("(t.order_no LIKE ? OR t.customer_name LIKE ? OR t.contact_phone LIKE ?)", kw, kw, kw)
	}
	if f.OrderNo != "" {
		model = model.WhereLike("t.order_no", "%"+f.OrderNo+"%")
	}
	if f.CustomerName != "" {
		model = model.WhereLike("t.customer_name", "%"+f.CustomerName+"%")
	}
	if f.ContactPhone != "" {
		model = model.WhereLike("t.contact_phone", "%"+f.ContactPhone+"%")
	}
	if f.Area != nil {
		model = model.Where("t.area", *f.Area)
	}
	if f.BusinessType != "" {
		model = model.WhereLike("t.business_type", "%"+f.BusinessType+"%")
	}
	if f.InstallAddress != "" {
		model = model.WhereLike("t.install_address", "%"+f.InstallAddress+"%")
	}
	if f.ScheduleDateStart != "" && f.ScheduleDateEnd != "" {
		model = model.WhereBetween("t.schedule_date", f.ScheduleDateStart, f.ScheduleDateEnd)
	}
	if f.VisitDateStart != "" && f.VisitDateEnd != "" {
		model = model.WhereBetween("t.visit_date", f.VisitDateStart, f.VisitDateEnd)
	}
	if f.CreatedDateStart != "" && f.CreatedDateEnd != "" {
		model = model.WhereBetween("t.created_at", parseDayStart(f.CreatedDateStart), parseDayEnd(f.CreatedDateEnd))
	}
	if f.AgentId > 0 {
		model = model.Where("t.agent_id", f.AgentId)
	}
	if f.TelemarketerId > 0 {
		model = model.Where("t.telemarketer_id", f.TelemarketerId)
	}
	if f.LastActionStart != "" && f.LastActionEnd != "" {
		model = model.WhereBetween("t.last_action_at", parseDayStart(f.LastActionStart), parseDayEnd(f.LastActionEnd))
	}
	if f.HasAgent {
		model = model.Where("t.agent_id > 0")
	}
	if f.OnlyMine {
		if role == of.RoleDispatcher {
			model = model.Where("t.dispatcher_id", userId)
		} else {
			model = model.Where("(t.telemarketer_id = ? OR t.agent_id = ?)", userId, userId)
		}
	}
	return model
}

func parseDayStart(s string) int64 {
	t, err := time.ParseInLocation("2006-01-02", s, time.Local)
	if err != nil {
		return 0
	}
	return t.Unix()
}

func parseDayEnd(s string) int64 {
	t, err := time.ParseInLocation("2006-01-02", s, time.Local)
	if err != nil {
		return 0
	}
	return t.Add(24*time.Hour - time.Second).Unix()
}

// toListItem 实体转列表项
func toListItem(ctx context.Context, cfg *PermConfig, role string, userId int64, row *listRow) in.ListItem {
	o := &row.Order
	item := in.ListItem{
		Id:               o.Id,
		OrderNo:          o.OrderNo,
		OrderStatus:      o.OrderStatus,
		StatusName:       of.StatusNameMap[o.OrderStatus],
		CustomerName:     o.CustomerName,
		ContactPhone:     o.ContactPhone,
		Area:             o.Area,
		AreaLabel:        row.AreaLabel,
		BusinessType:     o.BusinessType,
		ScheduleDate:     o.ScheduleDate,
		VisitDate:        o.VisitDate,
		AppointResult:    o.AppointResult,
		VisitResult:      o.VisitResult,
		TelemarketerId:   o.TelemarketerId,
		TelemarketerName: row.TelemarketerName,
		AgentId:          o.AgentId,
		AgentName:        row.AgentName,
		HandlerId:        o.HandlerId,
		UpdatedAt:        o.UpdatedAt,
		CreatedAt:        o.CreatedAt,
	}
	switch o.OrderStatus {
	case of.StatusPendingDispatch:
		item.HandlerName = row.DispatcherNames
		if item.HandlerName == "" {
			item.HandlerName = "派单员"
		}
	case of.StatusPendingAppoint, of.StatusPendingVisit:
		item.HandlerName = row.AgentName
	case of.StatusPendingHandle, of.StatusPendingFollow, of.StatusClosed:
		item.HandlerName = row.TelemarketerName
	case of.StatusCompleted:
		item.HandlerName = "-"
	}
	item.Actions = buildActions(cfg, role, userId, o, row.AppointFlag == 1)
	return item
}

// List 订单列表：权限缓存 + 计数 + 一次联查
func (s *sOrder) List(ctx context.Context, req *in.ListInp) (*in.ListModel, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return nil, err
	}
	if req.Deleted && !IsAdminRole(role) {
		return &in.ListModel{List: []in.ListItem{}}, nil
	}
	if cfg.ScopeOf(role).ScopeType == "none" {
		return &in.ListModel{List: []in.ListItem{}}, nil
	}

	page, size := req.Page, req.PageSize
	if page <= 0 {
		page = 1
	}
	if size <= 0 {
		size = 20
	}

	deletedFlag := 0
	if req.Deleted {
		deletedFlag = 1
	}
	countModel := dao.Order.Ctx(ctx).As("t").Where("t.is_deleted", deletedFlag)
	countModel = applyFilter(countModel, buildFilter(req), role, userId)
	countModel = cfg.ApplyScope(countModel, role, userId)

	listModel := orderListModel(ctx).Where("t.is_deleted", deletedFlag)
	listModel = applyFilter(listModel, buildFilter(req), role, userId)
	listModel = cfg.ApplyScope(listModel, role, userId)

	var (
		count int
		rows  []listRow
	)
	wg := sync.WaitGroup{}
	wg.Add(2)
	errCh := make(chan error, 2)
	go func() {
		defer wg.Done()
		v, countErr := countModel.Count()
		if countErr != nil {
			errCh <- countErr
			return
		}
		count = v
	}()
	go func() {
		defer wg.Done()
		if listErr := listModel.Fields(orderListFields()).Page(page, size).OrderDesc("t.id").Scan(&rows); listErr != nil {
			errCh <- listErr
		}
	}()
	wg.Wait()
	select {
	case err = <-errCh:
		return nil, err
	default:
	}

	list := make([]in.ListItem, 0, len(rows))
	for i := range rows {
		list = append(list, toListItem(ctx, cfg, role, userId, &rows[i]))
	}
	return &in.ListModel{List: list, PageRes: form.PageRes{Page: page, PageSize: size, Total: count}}, nil
}

// loadVisibleOrder 按可见性加载订单
func (s *sOrder) loadVisibleOrder(ctx context.Context, id int64) (*entity.Order, *PermConfig, string, int64, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return nil, nil, role, userId, err
	}
	var order entity.Order
	err = dao.Order.Ctx(ctx).Where("id", id).Scan(&order)
	if err != nil || order.Id == 0 {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	if order.IsDeleted == 1 && !IsAdminRole(role) {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	if !cfg.MatchScope(role, userId, order.OrderStatus, order.TelemarketerId, order.AgentId) {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	return &order, cfg, role, userId, nil
}

// View 订单详情：一次联查取全部展示字段
func (s *sOrder) View(ctx context.Context, id int64) (*in.DetailModel, error) {
	order, cfg, role, userId, err := s.loadVisibleOrder(ctx, id)
	if err != nil {
		return nil, err
	}
	var row listRow
	err = orderListModel(ctx).Where("t.id", id).Fields(orderListFields()).Scan(&row)
	if err != nil {
		return nil, err
	}

	detail := &in.DetailModel{}
	detail.ListItem = toListItem(ctx, cfg, role, userId, &row)
	detail.AvailableTimeDesc = order.AvailableTimeDesc
	detail.InstallAddress = order.InstallAddress
	detail.ExpiryDate = order.ExpiryDate
	detail.PrimaryTelNo = order.PrimaryTelNo
	detail.AppointTime = order.AppointTime
	detail.AppointDesc = order.AppointDesc
	detail.VisitFailReason = order.VisitFailReason
	detail.DealtBusinessType = order.DealtBusinessType
	detail.PortingStatus = order.PortingStatus
	detail.CustomerRealName = order.CustomerRealName
	detail.CustomerIdNumber = order.CustomerIdNumber
	detail.PaidAmount = order.PaidAmount
	detail.IsRuralOrder = order.IsRuralOrder
	detail.NewPhoneNo = order.NewPhoneNo
	detail.DeviceSerial = order.DeviceSerial
	detail.BroadbandAccount = order.BroadbandAccount
	detail.IsCompleted = order.IsCompleted
	detail.SubsidyAmount = order.SubsidyAmount
	detail.AgencyNo = order.AgencyNo
	detail.IsNew = order.IsNew
	detail.AttachmentId = order.AttachmentId
	detail.ArchiveReason = order.ArchiveReason
	detail.ArchiveRemark = order.ArchiveRemark
	detail.Remark = order.Remark
	detail.CreatedBy = order.CreatedBy
	detail.DispatcherId = order.DispatcherId
	detail.DispatcherName = row.DispatcherName
	return detail, nil
}

// FlowList 流程流水
func (s *sOrder) FlowList(ctx context.Context, orderId int64) (*in.FlowListModel, error) {
	if _, _, _, _, err := s.loadVisibleOrder(ctx, orderId); err != nil {
		return nil, err
	}
	var rows []entity.OrderFlow
	if err := dao.OrderFlow.Ctx(ctx).Where("order_id", orderId).OrderAsc("id").Scan(&rows); err != nil {
		return nil, err
	}
	list := make([]in.FlowItem, 0, len(rows))
	for _, r := range rows {
		payload := r.Payload
		if r.Action == of.ActionDispatch || r.Action == of.ActionReassign {
			payload = enrichDispatchPayload(ctx, r.TargetUserId, payload)
		}
		list = append(list, in.FlowItem{
			Id:           r.Id,
			Action:       r.Action,
			ActionName:   of.ActionNameMap[r.Action],
			FromStatus:   r.FromStatus,
			ToStatus:     r.ToStatus,
			OperatorId:   r.OperatorId,
			OperatorName: r.OperatorName,
			OwnerId:      r.OwnerId,
			TargetUserId: r.TargetUserId,
			Remark:       r.Remark,
			Payload:      payload,
			CreatedAt:    r.CreatedAt,
		})
	}
	return &in.FlowListModel{List: list}, nil
}

// CommentList 评论列表
func (s *sOrder) CommentList(ctx context.Context, orderId int64) (*in.CommentListModel, error) {
	if _, _, _, _, err := s.loadVisibleOrder(ctx, orderId); err != nil {
		return nil, err
	}
	var rows []struct {
		entity.OrderComment
		UserName string `json:"user_name"`
	}
	err := dao.OrderComment.Ctx(ctx).As("d").
		LeftJoin(dao.AdminUser.Table()+" u", "u.id = d.user_id").
		Fields("d.*, COALESCE(NULLIF(u.real_name, ''), u.nickname, u.username, '') AS user_name").
		Where("d.order_id", orderId).Where("d.is_deleted", 0).OrderAsc("d.created_at").Scan(&rows)
	if err != nil {
		return nil, err
	}
	list := make([]in.CommentItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.CommentItem{
			Id:        r.Id,
			UserId:    r.UserId,
			UserName:  r.UserName,
			Content:   r.Content,
			CreatedAt: r.CreatedAt,
		})
	}
	return &in.CommentListModel{List: list}, nil
}

// CommentAdd 新增评论
func (s *sOrder) CommentAdd(ctx context.Context, in2 *in.CommentAddInp) error {
	role := currentRole(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermCommentAdd) {
		return permDenied("当前角色没有填写详细情况的权限")
	}
	if _, _, _, _, err := s.loadVisibleOrder(ctx, in2.OrderId); err != nil {
		return err
	}
	_, err = dao.OrderComment.Ctx(ctx).Data(g.Map{
		"id":         time.Now().UnixNano(),
		"order_id":   in2.OrderId,
		"step":       in2.Step,
		"user_id":    currentUserId(ctx),
		"content":    in2.Content,
		"is_deleted": 0,
		"created_at": time.Now().Unix(),
		"updated_at": time.Now().Unix(),
	}).Insert()
	return err
}

// CommentDelete 删除自己的评论
func (s *sOrder) CommentDelete(ctx context.Context, id int64) error {
	role := currentRole(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermCommentDelete) {
		return permDenied("当前角色没有删除详细情况的权限")
	}
	var row entity.OrderComment
	one, err := dao.OrderComment.Ctx(ctx).Where("id", id).Where("is_deleted", 0).One()
	if err != nil || one == nil {
		return gerror.New("记录不存在")
	}
	if err := one.Struct(&row); err != nil {
		return gerror.New("记录不存在")
	}
	if _, _, _, _, err := s.loadVisibleOrder(ctx, row.OrderId); err != nil {
		return err
	}
	if row.UserId != currentUserId(ctx) && !IsAdminRole(currentRole(ctx)) {
		return permDenied("只能删除自己填写的内容")
	}
	_, err = dao.OrderComment.Ctx(ctx).Where("id", id).Data(g.Map{"is_deleted": 1, "updated_at": time.Now().Unix()}).Update()
	return err
}

// Agents 收单员列表
func (s *sOrder) Agents(ctx context.Context) (*in.AgentListModel, error) {
	return agentList(ctx, true)
}

func agentList(ctx context.Context, onlyActive bool) (*in.AgentListModel, error) {
	var rows []struct {
		Id   int64  `json:"id"`
		Name string `json:"name"`
	}
	model := dao.AdminUser.Ctx(ctx).As("u").
		LeftJoin(dao.AdminUserRole.Table()+" aur", "aur.user_id = u.id").
		LeftJoin(dao.AdminRole.Table()+" r", "r.id = aur.role_id").
		Where("r.key", "agent").
		Where("r.status", 1)
	if onlyActive {
		model = model.Where("u.status", 1)
	}
	err := model.Fields("u.id, COALESCE(NULLIF(u.real_name, ''), u.nickname, u.username) AS name").OrderAsc("u.id").Scan(&rows)
	if err != nil {
		return nil, err
	}
	list := make([]in.AgentItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.AgentItem{Id: r.Id, Name: r.Name})
	}
	return &in.AgentListModel{List: list}, nil
}

// Board 派单看板
func (s *sOrder) Board(ctx context.Context) (*in.BoardModel, error) {
	agents, err := agentList(ctx, true)
	if err != nil {
		return nil, err
	}
	result := make([]in.BoardAgent, 0, len(agents.List))
	if len(agents.List) == 0 {
		return &in.BoardModel{List: result}, nil
	}
	ids := make([]int64, 0, len(agents.List))
	index := make(map[int64]int)
	for i, a := range agents.List {
		ids = append(ids, a.Id)
		index[a.Id] = i
		result = append(result, in.BoardAgent{AgentId: a.Id, AgentName: a.Name, Orders: []in.BoardOrder{}})
	}
	var rows []struct {
		entity.Order
		AreaLabel string `json:"area_label"`
	}
	err = dao.Order.Ctx(ctx).As("o").
		LeftJoin(dao.SysDictType.Table()+" dt", "dt.type = 'area'").
		LeftJoin(dao.SysDictData.Table()+" dd", "dd.dict_type_id = dt.id AND dd.value = CAST(o.area AS CHAR)").
		Fields("o.*, IFNULL(dd.label, '') AS area_label").
		WhereIn("o.agent_id", ids).
		WhereIn("o.order_status", []int{of.StatusPendingAppoint, of.StatusPendingVisit}).
		Where("o.is_deleted", 0).
		OrderAsc("o.appoint_time").Scan(&rows)
	if err != nil {
		return nil, err
	}
	for _, r := range rows {
		i, ok := index[r.AgentId]
		if !ok {
			continue
		}
		result[i].Orders = append(result[i].Orders, in.BoardOrder{
			Id:           r.Id,
			OrderNo:      r.OrderNo,
			CustomerName: r.CustomerName,
			OrderStatus:  r.OrderStatus,
			StatusName:   of.StatusNameMap[r.OrderStatus],
			AppointTime:  r.AppointTime,
			VisitDate:    r.VisitDate,
			Area:         r.Area,
			AreaLabel:    r.AreaLabel,
		})
	}
	for i := range result {
		result[i].PendingCount = len(result[i].Orders)
	}
	return &in.BoardModel{List: result}, nil
}

// MyPerms 当前用户权限
func (s *sOrder) MyPerms(ctx context.Context) (*in.MyPermModel, error) {
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return nil, err
	}
	return &in.MyPermModel{Perms: cfg.MyPerms(currentRole(ctx))}, nil
}

// DownloadAttachment 鉴权下载附件
func (s *sOrder) DownloadAttachment(ctx context.Context, r *ghttp.Request, orderId int64, attachmentId int64) error {
	order, _, _, _, err := s.loadVisibleOrder(ctx, orderId)
	if err != nil {
		return err
	}
	if !strings.Contains(","+order.AttachmentId+",", ","+strconv.FormatInt(attachmentId, 10)+",") {
		return gerror.New("附件不属于该订单")
	}
	one, err := dao.SysAttachment.Ctx(ctx).Where("id", attachmentId).One()
	if err != nil || one == nil {
		return gerror.New("附件不存在")
	}
	url := one["url"].String()
	name := one["name"].String()
	path := filepath.Join("resource", "public", strings.TrimPrefix(url, "/"))
	content := gfile.GetBytes(path)
	if len(content) == 0 {
		return gerror.New("附件不存在")
	}
	r.Response.Header().Set("Content-Type", one["mimetype"].String())
	r.Response.Header().Set("Content-Disposition", "attachment; filename=\""+name+"\"")
	r.Response.Write(content)
	return nil
}
// userNameById 查用户姓名
func userNameById(ctx context.Context, id int64) string {
	if id <= 0 {
		return ""
	}
	one, err := dao.AdminUser.Ctx(ctx).Fields("real_name,nickname,username").Where("id", id).One()
	if err != nil || one == nil {
		return ""
	}
	if v := one["real_name"].String(); v != "" {
		return v
	}
	if v := one["nickname"].String(); v != "" {
		return v
	}
	return one["username"].String()
}
// enrichDispatchPayload 派单流水里的收单员 ID 换成姓名
func enrichDispatchPayload(ctx context.Context, targetUserId int64, payload string) string {
	if payload == "" {
		return payload
	}
	var data map[string]any
	if err := gjson.Unmarshal([]byte(payload), &data); err != nil {
		return payload
	}
	if _, ok := data["agent_id"]; !ok {
		return payload
	}
	agentId := targetUserId
	if agentId <= 0 {
		if v, ok := data["agent_id"].(float64); ok {
			agentId = int64(v)
		}
	}
	name := userNameById(ctx, agentId)
	if name == "" {
		return payload
	}
	delete(data, "agent_id")
	data["收单员"] = name
	raw, err := gjson.Marshal(data)
	if err != nil {
		return payload
	}
	return string(raw)
}