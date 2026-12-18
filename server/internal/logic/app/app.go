// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package applogic

import (
	"context"
	"strings"
	"time"

	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"

	"xygo/internal/dao"
	"xygo/internal/library/contexts"
	"xygo/internal/model/entity"
	"xygo/internal/service"
	in "xygo/internal/model/input/appin"
)

type sApp struct{}

func init() {
	service.RegisterApp(New())
}

func New() *sApp {
	return &sApp{}
}

// Latest 检查最新版本
func (s *sApp) Latest(ctx context.Context, currentCode int) (*in.AppVersionLatestModel, error) {
	var version entity.AppVersion
	err := dao.AppVersion.Ctx(ctx).Where("is_current", 1).Scan(&version)
	if err != nil || version.Id == 0 {
		return &in.AppVersionLatestModel{HasUpdate: false}, nil
	}
	if version.VersionCode <= currentCode {
		return &in.AppVersionLatestModel{HasUpdate: false}, nil
	}
	return &in.AppVersionLatestModel{
		HasUpdate: true,
		Version: &in.AppVersionItem{
			Id:          version.Id,
			VersionName: version.VersionName,
			VersionCode: version.VersionCode,
			FilePath:    version.FilePath,
			FileSize:    version.FileSize,
			Changelog:   version.Changelog,
			ForceUpdate: version.ForceUpdate == 1,
		},
	}, nil
}
// ==================== 版本管理 ====================

// List 版本列表
func (s *sApp) List(ctx context.Context, inp *in.AppVersionListInp) (*in.AppVersionListModel, error) {
	page, size := inp.Page, inp.PageSize
	if page <= 0 {
		page = 1
	}
	if size <= 0 {
		size = 20
	}
	total, err := dao.AppVersion.Ctx(ctx).Count()
	if err != nil {
		return nil, err
	}
	var rows []entity.AppVersion
	if err = dao.AppVersion.Ctx(ctx).OrderDesc("version_code").OrderDesc("id").Page(page, size).Scan(&rows); err != nil {
		return nil, err
	}
	list := make([]in.AppVersionAdminItem, 0, len(rows))
	for _, r := range rows {
		list = append(list, in.AppVersionAdminItem{
			Id:          r.Id,
			VersionName: r.VersionName,
			VersionCode: r.VersionCode,
			FilePath:    r.FilePath,
			FileSize:    r.FileSize,
			Changelog:   r.Changelog,
			ForceUpdate: r.ForceUpdate == 1,
			IsCurrent:   r.IsCurrent == 1,
			CreatedAt:   r.CreatedAt,
			UpdatedAt:   r.UpdatedAt,
		})
	}
	return &in.AppVersionListModel{List: list, Total: total, Page: page, PageSize: size}, nil
}

// Save 保存版本（新增或编辑）
func (s *sApp) Save(ctx context.Context, inp *in.AppVersionSaveInp) (*in.AppVersionSaveModel, error) {
	if strings.TrimSpace(inp.VersionName) == "" {
		return nil, gerror.New("版本名不能为空")
	}
	if inp.VersionCode <= 0 {
		return nil, gerror.New("版本号必须大于 0")
	}
	if strings.TrimSpace(inp.FilePath) == "" {
		return nil, gerror.New("请先上传 APK 文件")
	}
	now := int(time.Now().Unix())
	data := g.Map{
		"version_name": inp.VersionName,
		"version_code": inp.VersionCode,
		"file_path":    inp.FilePath,
		"file_size":    inp.FileSize,
		"changelog":    inp.Changelog,
		"force_update": boolToInt(inp.ForceUpdate),
		"is_current":   boolToInt(inp.IsCurrent),
		"updated_at":   now,
	}
	if inp.Id > 0 {
		cnt, err := dao.AppVersion.Ctx(ctx).Where("id", inp.Id).Count()
		if err != nil {
			return nil, err
		}
		if cnt == 0 {
			return nil, gerror.New("版本不存在")
		}
		if inp.IsCurrent {
			_, _ = dao.AppVersion.Ctx(ctx).Where("is_current", 1).WhereNot("id", inp.Id).Data(g.Map{"is_current": 0, "updated_at": now}).Update()
		}
		if _, err = dao.AppVersion.Ctx(ctx).Where("id", inp.Id).Data(data).Update(); err != nil {
			return nil, err
		}
		return &in.AppVersionSaveModel{Id: inp.Id}, nil
	}
	// 第一条版本默认设为当前
	cnt, err := dao.AppVersion.Ctx(ctx).Count()
	if err != nil {
		return nil, err
	}
	if cnt == 0 {
		data["is_current"] = 1
	}
	data["created_by"] = int64(contexts.GetUserId(ctx))
	data["created_at"] = now
	if inp.IsCurrent || cnt == 0 {
		_, _ = dao.AppVersion.Ctx(ctx).Where("is_current", 1).Data(g.Map{"is_current": 0, "updated_at": now}).Update()
	}
	// 表 id 不是自增，这里用纳秒时间戳生成主键
	id := time.Now().UnixNano()
	data["id"] = id
	if _, err = dao.AppVersion.Ctx(ctx).Data(data).Insert(); err != nil {
		return nil, err
	}
	return &in.AppVersionSaveModel{Id: id}, nil
}

// Delete 删除版本
func (s *sApp) Delete(ctx context.Context, id int64) error {
	one, err := dao.AppVersion.Ctx(ctx).Where("id", id).One()
	if err != nil {
		return err
	}
	if one.IsEmpty() {
		return gerror.New("版本不存在")
	}
	if _, err = dao.AppVersion.Ctx(ctx).Where("id", id).Delete(); err != nil {
		return err
	}
	// 删除的是当前版本时，自动把版本号最大的设为当前
	if one["is_current"].Int() == 1 {
		var next entity.AppVersion
		_ = dao.AppVersion.Ctx(ctx).OrderDesc("version_code").OrderDesc("id").Limit(1).Scan(&next)
		if next.Id > 0 {
			_, _ = dao.AppVersion.Ctx(ctx).Where("id", next.Id).Data(g.Map{"is_current": 1, "updated_at": time.Now().Unix()}).Update()
		}
	}
	return nil
}

// SetCurrent 设为当前版本
func (s *sApp) SetCurrent(ctx context.Context, id int64) error {
	cnt, err := dao.AppVersion.Ctx(ctx).Where("id", id).Count()
	if err != nil {
		return err
	}
	if cnt == 0 {
		return gerror.New("版本不存在")
	}
	now := time.Now().Unix()
	if _, err = dao.AppVersion.Ctx(ctx).Where("is_current", 1).WhereNot("id", id).Data(g.Map{"is_current": 0, "updated_at": now}).Update(); err != nil {
		return err
	}
	_, err = dao.AppVersion.Ctx(ctx).Where("id", id).Data(g.Map{"is_current": 1, "updated_at": now}).Update()
	return err
}

// Current 当前最新版本（供公开下载使用）
func (s *sApp) Current(ctx context.Context) (*in.AppVersionItem, error) {
	var version entity.AppVersion
	if err := dao.AppVersion.Ctx(ctx).Where("is_current", 1).OrderDesc("version_code").OrderDesc("id").Scan(&version); err != nil {
		return nil, err
	}
	if version.Id == 0 {
		// 没有设置当前版本时，取版本号最大的
		if err := dao.AppVersion.Ctx(ctx).OrderDesc("version_code").OrderDesc("id").Limit(1).Scan(&version); err != nil {
			return nil, err
		}
	}
	if version.Id == 0 {
		return nil, gerror.New("暂未发布安装包")
	}
	return &in.AppVersionItem{
		Id:          version.Id,
		VersionName: version.VersionName,
		VersionCode: version.VersionCode,
		FilePath:    version.FilePath,
		FileSize:    version.FileSize,
		Changelog:   version.Changelog,
		ForceUpdate: version.ForceUpdate == 1,
	}, nil
}

func boolToInt(v bool) int {
	if v {
		return 1
	}
	return 0
}
