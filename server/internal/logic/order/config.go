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
	"time"

	"github.com/gogf/gf/v2/frame/g"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	"xygo/internal/model/entity"
	in "xygo/internal/model/input/orderin"
)

// NotifyRuleList 通知规则列表
func (s *sOrder) NotifyRuleList(ctx context.Context) ([]in.NotifyRuleItem, error) {
	var rows []entity.OrderNotifyRule
	if err := dao.OrderNotifyRule.Ctx(ctx).OrderAsc("id").Scan(&rows); err != nil {
		return nil, err
	}
	list := make([]in.NotifyRuleItem, 0, len(rows))
	for _, r := range rows {
		item := in.NotifyRuleItem{
			Id:              r.Id,
			Action:          r.Action,
			ActionName:      of.ActionNameMap[r.Action],
			Enabled:         r.Enabled,
			ReceiverJson:    r.ReceiverJson,
			TitleTemplate:   r.TitleTemplate,
			ContentTemplate: r.ContentTemplate,
			Remark:          r.Remark,
		}
		if item.ActionName == "" {
			item.ActionName = r.Action
		}
		list = append(list, item)
	}
	return list, nil
}

// NotifyRuleSave 保存通知规则
func (s *sOrder) NotifyRuleSave(ctx context.Context, req *in.NotifyRuleSaveInp) error {
	if !IsAdminRole(currentRole(ctx)) {
		return permDenied("仅管理员可配置通知规则")
	}
	data := g.Map{
		"enabled":          req.Enabled,
		"receiver_json":    req.ReceiverJson,
		"title_template":   req.TitleTemplate,
		"content_template": req.ContentTemplate,
		"remark":           req.Remark,
		"updated_by":       currentUserId(ctx),
		"updated_at":       time.Now().Unix(),
	}
	count, err := dao.OrderNotifyRule.Ctx(ctx).Where("action", req.Action).Count()
	if err != nil {
		return err
	}
	if count > 0 {
		_, err = dao.OrderNotifyRule.Ctx(ctx).Where("action", req.Action).Data(data).Update()
		return err
	}
	data["id"] = time.Now().UnixNano()
	data["action"] = req.Action
	_, err = dao.OrderNotifyRule.Ctx(ctx).Data(data).Insert()
	return err
}
