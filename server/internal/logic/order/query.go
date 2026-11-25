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
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/gogf/gf/v2/os/gfile"
	"xygo/internal/model/input/form"

	"github.com/gogf/gf/v2/database/gdb"
	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/net/ghttp"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	in "xygo/internal/model/input/orderin"
	"xygo/internal/service"
)

type listRow struct {
	entity.Order
	TelemarketerName string `json:"telemarketer_name"`
	AgentName        string `json:"agent_name"`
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
}

func buildFilter(in *in.ListInp) listFilter {
	return listFilter{
		Statuses:          ParseStatusFilter(in.Statuses),
		Keyword:           in.Keyword,
		CustomerName:      in.CustomerName,
		ContactPhone:      in.ContactPhone,
		Area:              in.Area,
		BusinessType:      in.BusinessType,
		InstallAddress:    in.InstallAddress,
		ScheduleDateStart: in.ScheduleDateStart,
		ScheduleDateEnd:   in.ScheduleDateEnd,
		VisitDateStart:    in.VisitDateStart,
		VisitDateEnd:      in.VisitDateEnd,
		CreatedDateStart:  in.CreatedDateStart,
		CreatedDateEnd:    in.CreatedDateEnd,
		OnlyMine:          in.OnlyMine,
		AgentId:           in.AgentId,
		TelemarketerId:    in.TelemarketerId,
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
		start := parseDayStart(f.CreatedDateStart)
		end := parseDayEnd(f.CreatedDateEnd)
		model = model.WhereBetween("t.created_at", start, end)
	}
	if f.AgentId > 0 {
		model = model.Where("t.agent_id", f.AgentId)
	}
	if f.TelemarketerId > 0 {
		model = model.Where("t.telemarketer_id", f.TelemarketerId)
	}
	if f.OnlyMine {
		switch role {
		case of.RoleDispatcher:
			model = model.Where("t.dispatcher_id", userId)
		default:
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
func toListItem(ctx context.Context, cfg *PermConfig, role string, userId int64, row *listRow, areaLabel map[string]string, appointSet map[int64]bool) in.ListItem {
	item := in.ListItem{
		Id:                row.Id,
		OrderNo:           row.OrderNo,
		OrderStatus:       row.OrderStatus,
		StatusName:        of.StatusNameMap[row.OrderStatus],
		CustomerName:      row.CustomerName,
		ContactPhone:      row.ContactPhone,
		Area:              row.Area,
		AreaLabel:         areaLabel[strconv.Itoa(row.Area)],
		BusinessType:      row.BusinessType,
		ScheduleDate:      row.ScheduleDate,
		VisitDate:         row.VisitDate,
		AppointResult:     row.AppointResult,
		VisitResult:       row.VisitResult,
		TelemarketerId:    row.TelemarketerId,
		TelemarketerName:  row.TelemarketerName,
		AgentId:           row.AgentId,
		AgentName:         row.AgentName,
		HandlerId:         row.HandlerId,
		UpdatedAt:         row.UpdatedAt,
		CreatedAt:         row.CreatedAt,
	}
	// 当前责任人
	switch row.OrderStatus {
	case of.StatusPendingDispatch:
		item.HandlerName = "派单员"
	case of.StatusPendingAppoint, of.StatusPendingVisit:
		item.HandlerName = row.AgentName
	case of.StatusPendingHandle, of.StatusPendingFollow, of.StatusClosed:
		item.HandlerName = row.TelemarketerName
	case of.StatusCompleted:
		item.HandlerName = "—"
	}
	item.Actions = buildActions(cfg, role, userId, &row.Order, appointSet[row.Id])
	return item
}

// areaLabelMap 区县字典
func areaLabelMap(ctx context.Context) map[string]string {
	result := make(map[string]string)
	items, err := service.Dict().GetByType(ctx, "area")
	if err != nil {
		return result
	}
	for _, item := range items {
		result[item.Value] = item.Label
	}
	return result
}

// List 订单列表
func (s *sOrder) List(ctx context.Context, req *in.ListInp) (*in.ListModel, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := LoadPermConfig(ctx)
	if err != nil {
		return nil, err
	}
	if cfg.ScopeOf(role).ScopeType == "none" {
		return &in.ListModel{List: []in.ListItem{}}, nil
	}

	model := dao.Order.Ctx(ctx).As("t").
		LeftJoin(dao.AdminUser.Table()+" tele", "tele.id = t.telemarketer_id").
		LeftJoin(dao.AdminUser.Table()+" ag", "ag.id = t.agent_id").
		Where("t.is_deleted", 0)
	model = applyFilter(model, buildFilter(req), role, userId)
	model = cfg.ApplyScope(model, role, userId)

	count, err := model.Count()
	if err != nil {
		return nil, err
	}
	page, size := req.Page, req.PageSize
	if page <= 0 {
		page = 1
	}
	if size <= 0 {
		size = 20
	}
	var rows []listRow
	err = model.Fields("t.*, "+
		"COALESCE(NULLIF(tele.real_name, ''), tele.nickname, '') AS telemarketer_name, "+
		"COALESCE(NULLIF(ag.real_name, ''), ag.nickname, '') AS agent_name").
		Page(page, size).OrderDesc("t.id").Scan(&rows)
	if err != nil {
		return nil, err
	}

	labels := areaLabelMap(ctx)
	appointSet, err := appointOrderSet(ctx, rows)
	if err != nil {
		return nil, err
	}
	list := make([]in.ListItem, 0, len(rows))
	for i := range rows {
		list = append(list, toListItem(ctx, cfg, role, userId, &rows[i], labels, appointSet))
	}
	return &in.ListModel{
		List:    list,
		PageRes: formPage(req.Page, size, count),
	}, nil
}

func formPage(page, size int, total int) form.PageRes {
	p := page
	if p <= 0 {
		p = 1
	}
	return form.PageRes{Page: p, PageSize: size, Total: total}
}

// appointOrderSet 查询已有预约流水的订单集合，用于判断能否改派
func appointOrderSet(ctx context.Context, rows []listRow) (map[int64]bool, error) {
	set := make(map[int64]bool)
	if len(rows) == 0 {
		return set, nil
	}
	ids := make([]int64, 0, len(rows))
	for _, r := range rows {
		ids = append(ids, r.Id)
	}
	var hits []struct {
		OrderId int64 `json:"order_id"`
	}
	err := dao.OrderFlow.Ctx(ctx).Fields("order_id").WhereIn("order_id", ids).Where("action", of.ActionAppoint).Group("order_id").Scan(&hits)
	if err != nil {
		return set, err
	}
	for _, h := range hits {
		set[h.OrderId] = true
	}
	return set, nil
}

// loadVisibleOrder 按可见性加载订单
func (s *sOrder) loadVisibleOrder(ctx context.Context, id int64) (*entity.Order, *PermConfig, string, int64, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := LoadPermConfig(ctx)
	if err != nil {
		return nil, nil, role, userId, err
	}
	order, err := dao.Order.Ctx(ctx).Where("id", id).Where("is_deleted", 0).One()
	if err != nil || order == nil {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	var entityOrder entity.Order
	if err := order.Struct(&entityOrder); err != nil {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	if !cfg.MatchScope(role, userId, entityOrder.OrderStatus, entityOrder.TelemarketerId, entityOrder.AgentId) {
		return nil, nil, role, userId, gerror.New("订单不存在或无权查看")
	}
	return &entityOrder, cfg, role, userId, nil
}

// View 订单详情
func (s *sOrder) View(ctx context.Context, id int64) (*in.DetailModel, error) {
	order, cfg, role, userId, err := s.loadVisibleOrder(ctx, id)
	if err != nil {
		return nil, err
	}
	labels := areaLabelMap(ctx)

	var teleName, agentName string
	teleName = userNameById(ctx, order.TelemarketerId)
	agentName = userNameById(ctx, order.AgentId)

	appointCount, err := dao.OrderFlow.Ctx(ctx).Where("order_id", order.Id).Where("action", of.ActionAppoint).Count()
	if err != nil {
		return nil, err
	}

	detail := &in.DetailModel{}
	row := listRow{Order: *order, TelemarketerName: teleName, AgentName: agentName}
	detail.ListItem = toListItem(ctx, cfg, role, userId, &row, labels, map[int64]bool{order.Id: appointCount > 0})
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
	detail.DispatcherName = userNameById(ctx, order.DispatcherId)
	return detail, nil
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
		name := r.OperatorName
		if name == "" {
			name = userNameById(ctx, r.OperatorId)
		}
		list = append(list, in.FlowItem{
			Id:           r.Id,
			Action:       r.Action,
			ActionName:   of.ActionNameMap[r.Action],
			FromStatus:   r.FromStatus,
			ToStatus:     r.ToStatus,
			OperatorId:   r.OperatorId,
			OperatorName: name,
			OwnerId:      r.OwnerId,
			TargetUserId: r.TargetUserId,
			Remark:       r.Remark,
			Payload:      r.Payload,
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
	var rows []entity.OrderComment
	if err := dao.OrderComment.Ctx(ctx).Where("order_id", orderId).Where("is_deleted", 0).OrderAsc("created_at").Scan(&rows); err != nil {
		return nil, err
	}
	list := make([]in.CommentItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.CommentItem{
			Id:        r.Id,
			UserId:    r.UserId,
			UserName:  userNameById(ctx, r.UserId),
			Content:   r.Content,
			CreatedAt: r.CreatedAt,
		})
	}
	return &in.CommentListModel{List: list}, nil
}

// CommentAdd 新增评论
func (s *sOrder) CommentAdd(ctx context.Context, in2 *in.CommentAddInp) error {
	role := currentRole(ctx)
	cfg, err := LoadPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermCommentAdd) {
		return permDenied("当前角色没有评论权限")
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
	var row entity.OrderComment
	one, err := dao.OrderComment.Ctx(ctx).Where("id", id).Where("is_deleted", 0).One()
	if err != nil || one == nil {
		return gerror.New("评论不存在")
	}
	if err := one.Struct(&row); err != nil {
		return gerror.New("评论不存在")
	}
	if _, _, _, _, err := s.loadVisibleOrder(ctx, row.OrderId); err != nil {
		return err
	}
	if row.UserId != currentUserId(ctx) && !IsAdminRole(currentRole(ctx)) {
		return permDenied("只能删除自己的评论")
	}
	_, err = dao.OrderComment.Ctx(ctx).Where("id", id).Data(g.Map{"is_deleted": 1, "updated_at": time.Now().Unix()}).Update()
	return err
}

// Agents 收单员列表
func (s *sOrder) Agents(ctx context.Context) (*in.AgentListModel, error) {
	return agentList(ctx, true)
}

// agentList 取收单员，onlyActive=true 只取启用账号
func agentList(ctx context.Context, onlyActive bool) (*in.AgentListModel, error) {
	var rows []struct {
		Id   int64  `json:"id"`
		Name string `json:"name"`
	}
	// 收单员角色
	model2 := dao.AdminUser.Ctx(ctx).As("u").
		LeftJoin(dao.AdminUserRole.Table()+" aur", "aur.user_id = u.id").
		LeftJoin(dao.AdminRole.Table()+" r", "r.id = aur.role_id").
		Where("r.key", "agent").
		Where("r.status", 1)
	if onlyActive {
		model2 = model2.Where("u.status", 1)
	}
	err := model2.Fields("u.id, COALESCE(NULLIF(u.real_name, ''), u.nickname, u.username) AS name").OrderAsc("u.id").Scan(&rows)
	if err != nil {
		return nil, err
	}
	list := make([]in.AgentItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.AgentItem{Id: r.Id, Name: r.Name})
	}
	return &in.AgentListModel{List: list}, nil
}

// Board 派单看板：收单员及其待预约、待上门订单
func (s *sOrder) Board(ctx context.Context) (*in.BoardModel, error) {
	agents, err := agentList(ctx, true)
	if err != nil {
		return nil, err
	}
	labels := areaLabelMap(ctx)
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

	var rows []entity.Order
	err = dao.Order.Ctx(ctx).
		WhereIn("agent_id", ids).
		WhereIn("order_status", []int{of.StatusPendingAppoint, of.StatusPendingVisit}).
		Where("is_deleted", 0).
		OrderAsc("appoint_time").Scan(&rows)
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
			AreaLabel:    labels[strconv.Itoa(r.Area)],
		})
	}
	for i := range result {
		result[i].PendingCount = len(result[i].Orders)
	}
	return &in.BoardModel{List: result}, nil
}

// MyPerms 当前用户权限
func (s *sOrder) MyPerms(ctx context.Context) (*in.MyPermModel, error) {
	cfg, err := LoadPermConfig(ctx)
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
	if err != nil {
		return gerror.Wrap(err, "读取附件失败")
	}
	r.Response.Header().Set("Content-Type", one["mimetype"].String())
	r.Response.Header().Set("Content-Disposition", "attachment; filename=\""+name+"\"")
	r.Response.Write(content)
	return nil
}
