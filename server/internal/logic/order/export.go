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
	"fmt"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/gogf/gf/v2/encoding/gjson"
	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/net/ghttp"
	"github.com/gogf/gf/v2/os/gfile"
	"github.com/gogf/gf/v2/os/gtime"
	"github.com/xuri/excelize/v2"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	in "xygo/internal/model/input/orderin"
)

// defaultTemplateFile 内置导出模板
const defaultTemplateFile = "resource/template/download/移动业务表格.xlsx"

// TemplateList 导出模板列表
func (s *sOrder) TemplateList(ctx context.Context) ([]in.TemplateItem, error) {
	var rows []entity.OrderExportTemplate
	err := dao.OrderExportTemplate.Ctx(ctx).Where("is_deleted", 0).OrderDesc("id").Scan(&rows)
	if err != nil {
		return nil, err
	}
	list := make([]in.TemplateItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.TemplateItem{
			Id:           r.Id,
			Name:         r.Name,
			AttachmentId: r.AttachmentId,
			ColumnMap:    r.ColumnMap,
			IsEnabled:    r.IsEnabled,
			Remark:       r.Remark,
			UpdatedAt:    r.UpdatedAt,
		})
	}
	return list, nil
}

// TemplateUpload 上传并登记模板，附件需先走通用上传接口
func (s *sOrder) TemplateUpload(ctx context.Context, req *in.TemplateUploadInp) (*in.TemplateItem, error) {
	if IsAdminRole(currentRole(ctx)) == false {
		return nil, permDenied("仅管理员可管理导出模板")
	}
	att, err := dao.SysAttachment.Ctx(ctx).Where("id", req.AttachmentId).One()
	if err != nil || att == nil {
		return nil, gerror.New("附件不存在")
	}
	path := filepath.Join("resource", "public", strings.TrimPrefix(att["url"].String(), "/"))
	if !gfile.Exists(path) {
		return nil, gerror.New("模板文件不存在")
	}
	f, err := excelize.OpenFile(path)
	if err != nil {
		return nil, gerror.Wrap(err, "解析模板失败")
	}
	defer f.Close()
	sheet := f.GetSheetName(0)
	rows, err := f.GetRows(sheet)
	if err != nil || len(rows) == 0 {
		return nil, gerror.New("模板缺少表头")
	}
	columnMap := make(map[string]string, len(rows[0]))
	for _, h := range rows[0] {
		h = strings.TrimSpace(h)
		if h == "" {
			continue
		}
		if key, ok := headerFieldMap[h]; ok {
			columnMap[h] = key
		}
	}
	raw, _ := gjson.Marshal(columnMap)

	id := time.Now().UnixNano()
	name := req.Name
	if name == "" {
		name = "订单导出模板"
	}
	_, err = dao.OrderExportTemplate.Ctx(ctx).Data(g.Map{
		"id":            id,
		"name":          name,
		"attachment_id": req.AttachmentId,
		"column_map":    string(raw),
		"is_enabled":    0,
		"remark":        req.Remark,
		"created_by":    currentUserId(ctx),
		"created_at":    time.Now().Unix(),
		"updated_by":    currentUserId(ctx),
		"updated_at":    time.Now().Unix(),
		"is_deleted":    0,
	}).Insert()
	if err != nil {
		return nil, err
	}
	return &in.TemplateItem{
		Id:           id,
		Name:         name,
		AttachmentId: req.AttachmentId,
		ColumnMap:    string(raw),
		IsEnabled:    0,
		Remark:       req.Remark,
	}, nil
}

// TemplateEnable 启用模板，同时间只允许一个
func (s *sOrder) TemplateEnable(ctx context.Context, id int64) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可管理导出模板")
	}
	_, err := dao.OrderExportTemplate.Ctx(ctx).Where("id !=", id).Data(g.Map{"is_enabled": 0, "updated_at": time.Now().Unix()}).Update()
	if err != nil {
		return err
	}
	_, err = dao.OrderExportTemplate.Ctx(ctx).Where("id", id).Data(g.Map{"is_enabled": 1, "updated_by": currentUserId(ctx), "updated_at": time.Now().Unix()}).Update()
	return err
}

// TemplateDelete 删除模板
func (s *sOrder) TemplateDelete(ctx context.Context, id int64) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可管理导出模板")
	}
	var row entity.OrderExportTemplate
	one, err := dao.OrderExportTemplate.Ctx(ctx).Where("id", id).Where("is_deleted", 0).One()
	if err != nil || one == nil {
		return gerror.New("模板不存在")
	}
	_ = one.Struct(&row)
	if row.IsEnabled == 1 {
		return gerror.New("启用中的模板不能删除")
	}
	_, err = dao.OrderExportTemplate.Ctx(ctx).Where("id", id).Data(g.Map{"is_deleted": 1, "updated_at": time.Now().Unix()}).Update()
	return err
}

// TemplateDownload 下载模板文件
func (s *sOrder) TemplateDownload(ctx context.Context, r *ghttp.Request, id int64) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可管理导出模板")
	}
	if id <= 0 {
		content := gfile.GetBytes(defaultTemplateFile)
		if len(content) == 0 {
			return gerror.New("内置模板不存在")
		}
		r.Response.Header().Set("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
		r.Response.Header().Set("Content-Disposition", "attachment; filename=\"order-template.xlsx\"")
		r.Response.Write(content)
		return nil
	}
	var row entity.OrderExportTemplate
	one, err := dao.OrderExportTemplate.Ctx(ctx).Where("id", id).One()
	if err != nil || one == nil {
		return gerror.New("模板不存在")
	}
	_ = one.Struct(&row)
	att, err := dao.SysAttachment.Ctx(ctx).Where("id", row.AttachmentId).One()
	if err != nil || att == nil {
		return gerror.New("模板文件不存在")
	}
	path := filepath.Join("resource", "public", strings.TrimPrefix(att["url"].String(), "/"))
	content := gfile.GetBytes(path)
	if len(content) == 0 {
		return gerror.New("模板文件不存在")
	}
	r.Response.Header().Set("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
	r.Response.Header().Set("Content-Disposition", "attachment; filename=\"order-template.xlsx\"")
	r.Response.Write(content)
	return nil
}

// headerFieldMap 模板表头到字段键
var headerFieldMap = map[string]string{
	"上门日期":       "visitDate",
	"排单日期":       "scheduleDate",
	"姓名":         "customerName",
	"时间":         "availableTimeDesc",
	"区域":         "areaLabel",
	"安装地址":       "installAddress",
	"联系电话":       "contactPhone",
	"预约业务":       "businessType",
	"到期":         "expiryDate",
	"主卡号码":       "primaryTelNo",
	"详细情况":       "lastComment",
	"话务员":        "telemarketerName",
	"收单员":        "agentName",
	"收单预约情况":     "appointDesc",
	"话务二次回访情况":   "archiveRemark",
	"成交业务":       "dealtBusinessType",
	"携转情况":       "portingStatus",
	"客户实际姓名":     "customerRealName",
	"身份证号码":      "customerIdNumber",
	"实缴额度":       "paidAmount",
	"是否乡下单":      "isRuralOrder",
	"新开号码":       "newPhoneNo",
	"终端串码":       "deviceSerial",
	"宽带账号":       "broadbandAccount",
	"是否完工":       "isCompleted",
	"话补":         "subsidyAmount",
	"工号":         "agencyNo",
	"是否纯新增":      "isNew",
	"预约结果":       "appointResultName",
	"上门结果":       "visitResultName",
}

// Export 导出订单
func (s *sOrder) Export(ctx context.Context, r *ghttp.Request, req *in.ListInp) error {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := LoadPermConfig(ctx)
	if err != nil {
		return err
	}
	if !cfg.CanDo(role, of.PermExport) {
		return permDenied("当前角色没有导出权限")
	}

	model := dao.Order.Ctx(ctx).As("t").
		LeftJoin(dao.AdminUser.Table()+" tele", "tele.id = t.telemarketer_id").
		LeftJoin(dao.AdminUser.Table()+" ag", "ag.id = t.agent_id").
		Where("t.is_deleted", 0)
	model = applyFilter(model, buildFilter(req), role, userId)
	model = cfg.ApplyScope(model, role, userId)

	var rows []listRow
	err = model.Fields("t.*, " +
		"COALESCE(NULLIF(tele.real_name, ''), tele.nickname, tele.username, '') AS telemarketer_name, " +
		"COALESCE(NULLIF(ag.real_name, ''), ag.nickname, ag.username, '') AS agent_name").
		OrderDesc("t.id").Limit(5000).Scan(&rows)
	if err != nil {
		return err
	}

	templatePath, columnMap, err := enabledTemplate(ctx)
	if err != nil {
		return err
	}
	f, err := excelize.OpenFile(templatePath)
	if err != nil {
		return gerror.Wrap(err, "打开导出模板失败")
	}
	defer f.Close()
	sheet := f.GetSheetName(0)
	headerRows, err := f.GetRows(sheet)
	if err != nil || len(headerRows) == 0 {
		return gerror.New("模板缺少表头")
	}
	headers := headerRows[0]

	labels := areaLabelMap(ctx)
	for i, row := range rows {
		values := exportCellValues(ctx, &row, labels, columnMap)
		line := i + 2
		for col := 0; col < len(headers); col++ {
			header := strings.TrimSpace(headers[col])
			if header == "" {
				continue
			}
			fieldKey, ok := headerFieldMap[header]
			if !ok && columnMap != nil {
				fieldKey, ok = columnMap[header]
			}
			if !ok {
				continue
			}
			value, exists := values[fieldKey]
			if !exists || value == nil {
				continue
			}
			cell, _ := excelize.CoordinatesToCellName(col+1, line)
			switch fieldKey {
			case "paidAmount", "subsidyAmount":
				if num, err := strconv.ParseFloat(fmt.Sprintf("%v", value), 64); err == nil {
					_ = f.SetCellValue(sheet, cell, num)
					continue
				}
				_ = f.SetCellStr(sheet, cell, fmt.Sprintf("%v", value))
			default:
				// 其余一律按文本写入，避免身份证、电话变科学计数
				_ = f.SetCellStr(sheet, cell, fmt.Sprintf("%v", value))
			}
		}
	}

	buf, err := f.WriteToBuffer()
	if err != nil {
		return gerror.Wrap(err, "生成导出文件失败")
	}
	fileName := fmt.Sprintf("订单导出-%s.xlsx", time.Now().Format("20060102150405"))
	r.Response.Header().Set("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
	r.Response.Header().Set("Content-Disposition", fmt.Sprintf(`attachment; filename="%s"`, fileName))
	r.Response.Write(buf.Bytes())
	return nil
}

// enabledTemplate 取启用的模板，没有则用内置
func enabledTemplate(ctx context.Context) (string, map[string]string, error) {
	var row entity.OrderExportTemplate
	err := dao.OrderExportTemplate.Ctx(ctx).Where("is_enabled", 1).Where("is_deleted", 0).OrderDesc("id").Limit(1).Scan(&row)
	if err != nil || row.Id == 0 {
		return defaultTemplateFile, nil, nil
	}
	att, err := dao.SysAttachment.Ctx(ctx).Where("id", row.AttachmentId).One()
	if err != nil || att == nil {
		return defaultTemplateFile, nil, nil
	}
	path := filepath.Join("resource", "public", strings.TrimPrefix(att["url"].String(), "/"))
	if !gfile.Exists(path) {
		return defaultTemplateFile, nil, nil
	}
	columnMap := make(map[string]string)
	if row.ColumnMap != "" {
		_ = gjson.Unmarshal([]byte(row.ColumnMap), &columnMap)
	}
	return path, columnMap, nil
}

// exportCellValues 组装单行导出的字段值
func exportCellValues(ctx context.Context, row *listRow, labels map[string]string, columnMap map[string]string) map[string]any {
	appointResultName := ""
	switch row.AppointResult {
	case 1:
		appointResultName = "成功"
	case 2:
		appointResultName = "失败"
	}
	visitResultName := ""
	switch row.VisitResult {
	case 1:
		visitResultName = "成交"
	case 2:
		visitResultName = "未成交"
	}
	formatTime := func(t *gtime.Time) string {
		if t == nil {
			return ""
		}
		return t.Format("Y-m-d")
	}

	var lastComment struct {
		Content string `json:"content"`
	}
	_ = dao.OrderComment.Ctx(ctx).Fields("content").Where("order_id", row.Id).Where("is_deleted", 0).OrderDesc("created_at").Limit(1).Scan(&lastComment)

	return map[string]any{
		"visitDate":         formatTime(row.VisitDate),
		"scheduleDate":      formatTime(row.ScheduleDate),
		"customerName":      row.CustomerName,
		"availableTimeDesc": row.AvailableTimeDesc,
		"areaLabel":         labels[strconv.Itoa(row.Area)],
		"installAddress":    row.InstallAddress,
		"contactPhone":      row.ContactPhone,
		"businessType":      row.BusinessType,
		"expiryDate":        row.ExpiryDate,
		"primaryTelNo":      row.PrimaryTelNo,
		"lastComment":       lastComment.Content,
		"telemarketerName":  row.TelemarketerName,
		"agentName":         row.AgentName,
		"appointDesc":       row.AppointDesc,
		"archiveRemark":     row.ArchiveRemark,
		"dealtBusinessType": row.DealtBusinessType,
		"portingStatus":     row.PortingStatus,
		"customerRealName":  row.CustomerRealName,
		"customerIdNumber":  row.CustomerIdNumber,
		"paidAmount":        strconv.FormatFloat(row.PaidAmount, 'f', 2, 64),
		"isRuralOrder":      map[int]string{1: "是", 0: "否"}[row.IsRuralOrder],
		"newPhoneNo":        row.NewPhoneNo,
		"deviceSerial":      row.DeviceSerial,
		"broadbandAccount":  row.BroadbandAccount,
		"isCompleted":       map[int]string{1: "已完工", 0: "未完工"}[row.IsCompleted],
		"subsidyAmount":     strconv.FormatFloat(row.SubsidyAmount, 'f', 2, 64),
		"agencyNo":          row.AgencyNo,
		"isNew":             row.IsNew,
		"appointResultName": appointResultName,
		"visitResultName":   visitResultName,
	}
}