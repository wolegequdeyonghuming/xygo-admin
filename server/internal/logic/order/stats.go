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
	"time"

	of "xygo/internal/consts/orderflow"
	"xygo/internal/dao"
	in "xygo/internal/model/input/orderin"
)

// Stats 首页统计：一条 SQL 条件聚合，按角色筛数据范围
func (s *sOrder) Stats(ctx context.Context) (*in.StatsModel, error) {
	role := currentRole(ctx)
	userId := currentUserId(ctx)
	cfg, err := cachedPermConfig(ctx)
	if err != nil {
		return nil, err
	}

	now := time.Now()
	dayStart := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location()).Unix()
	dayEnd := dayStart + 86399
	monthStart := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location()).Unix()
	monthEnd := now.Unix()
	today := now.Format("2006-01-02")

	model := dao.Order.Ctx(ctx).As("t").Where("t.is_deleted", 0)
	switch role {
	case "telemarketer":
		model = model.Where("t.telemarketer_id", userId)
	case "agent":
		model = model.Where("t.agent_id", userId)
	}
	model = cfg.ApplyScope(model, role, userId)

	fields := fmt.Sprintf(
		"IFNULL(SUM(CASE WHEN t.created_at BETWEEN %d AND %d THEN 1 ELSE 0 END),0) AS today_record, "+
			"IFNULL(SUM(CASE WHEN t.created_at BETWEEN %d AND %d THEN 1 ELSE 0 END),0) AS month_record, "+
			"COUNT(*) AS all_record, "+
			"IFNULL(SUM(CASE WHEN t.order_status = %d THEN 1 ELSE 0 END),0) AS pending_appoint, "+
			"IFNULL(SUM(CASE WHEN t.order_status = %d THEN 1 ELSE 0 END),0) AS pending_visit, "+
			"IFNULL(SUM(CASE WHEN t.order_status = %d THEN 1 ELSE 0 END),0) AS completed, "+
			"IFNULL(SUM(CASE WHEN t.order_status = %d AND t.last_action_at BETWEEN %d AND %d THEN 1 ELSE 0 END),0) AS today_completed, "+
			"IFNULL(SUM(CASE WHEN t.visit_date = '%s' THEN 1 ELSE 0 END),0) AS today_visit, "+
			"IFNULL(SUM(CASE WHEN t.order_status = %d THEN 1 ELSE 0 END),0) AS pending_dispatch, "+
			"IFNULL(SUM(CASE WHEN t.agent_id > 0 THEN 1 ELSE 0 END),0) AS dispatched",
		dayStart, dayEnd,
		monthStart, monthEnd,
		of.StatusPendingAppoint,
		of.StatusPendingVisit,
		of.StatusCompleted,
		of.StatusCompleted, dayStart, dayEnd,
		today,
		of.StatusPendingDispatch,
	)

	one, err := model.Fields(fields).One()
	if err != nil {
		return nil, err
	}
	result := &in.StatsModel{}
	if one == nil {
		return result, nil
	}
	if err := one.Struct(result); err != nil {
		return nil, err
	}
	return result, nil
}