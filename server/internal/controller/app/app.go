// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

package app

import (
	"context"
	"io"
	"path/filepath"
	"strings"

	"github.com/gogf/gf/v2/errors/gerror"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/net/ghttp"
	"github.com/gogf/gf/v2/os/gfile"

	"xygo/api/app"
	"xygo/internal/library/storager"
	in "xygo/internal/model/input/appin"
	"xygo/internal/service"
)

type ControllerV1 struct{}

func NewV1() *ControllerV1 {
	return &ControllerV1{}
}

// AppVersionLatest 检查更新
func (c *ControllerV1) AppVersionLatest(ctx context.Context, req *appapi.AppVersionLatestReq) (res *appapi.AppVersionLatestRes, err error) {
	data, err := service.App().Latest(ctx, req.CurrentCode)
	if err != nil {
		return nil, err
	}
	return &appapi.AppVersionLatestRes{AppVersionLatestModel: *data}, nil
}

// ==================== 版本管理 ====================

// AppVersionList 版本列表
func (c *ControllerV1) AppVersionList(ctx context.Context, req *appapi.AppVersionListReq) (res *appapi.AppVersionListRes, err error) {
	data, err := service.App().List(ctx, &req.AppVersionListInp)
	if err != nil {
		return nil, err
	}
	return &appapi.AppVersionListRes{AppVersionListModel: *data}, nil
}

// AppVersionSave 保存版本
func (c *ControllerV1) AppVersionSave(ctx context.Context, req *appapi.AppVersionSaveReq) (res *appapi.AppVersionSaveRes, err error) {
	data, err := service.App().Save(ctx, &req.AppVersionSaveInp)
	if err != nil {
		return nil, err
	}
	return &appapi.AppVersionSaveRes{AppVersionSaveModel: *data}, nil
}

// AppVersionDelete 删除版本
func (c *ControllerV1) AppVersionDelete(ctx context.Context, req *appapi.AppVersionDeleteReq) (res *appapi.AppVersionDeleteRes, err error) {
	if err = service.App().Delete(ctx, req.Id); err != nil {
		return nil, err
	}
	return &appapi.AppVersionDeleteRes{}, nil
}

// AppVersionSetCurrent 设为当前版本
func (c *ControllerV1) AppVersionSetCurrent(ctx context.Context, req *appapi.AppVersionSetCurrentReq) (res *appapi.AppVersionSetCurrentRes, err error) {
	if err = service.App().SetCurrent(ctx, req.Id); err != nil {
		return nil, err
	}
	return &appapi.AppVersionSetCurrentRes{}, nil
}

// AppVersionUpload 上传 APK
func (c *ControllerV1) AppVersionUpload(ctx context.Context, req *appapi.AppVersionUploadReq) (res *appapi.AppVersionUploadRes, err error) {
	r := g.RequestFromCtx(ctx)
	upFile := r.GetUploadFile("file")
	if upFile == nil {
		return nil, gerror.New("请选择 APK 文件")
	}
	ext := strings.ToLower(strings.TrimPrefix(filepath.Ext(upFile.Filename), "."))
	if ext != "apk" {
		return nil, gerror.New("只能上传 .apk 文件")
	}
	if upFile.Size > 300*1024*1024 {
		return nil, gerror.New("安装包不能超过 300MB")
	}
	reader, err := upFile.Open()
	if err != nil {
		return nil, err
	}
	defer reader.Close()
	data, err := io.ReadAll(reader)
	if err != nil {
		return nil, err
	}
	result, err := storager.Instance(ctx).Upload(ctx, &storager.UploadFile{
		Data:     data,
		Filename: upFile.Filename,
		Ext:      "apk",
		MimeType: "application/vnd.android.package-archive",
		Size:     int64(len(data)),
	})
	if err != nil {
		return nil, gerror.Wrap(err, "上传安装包失败")
	}
	return &appapi.AppVersionUploadRes{AppVersionUploadModel: in.AppVersionUploadModel{
		URL:  result.FullUrl,
		Path: result.RelPath,
		Size: int64(len(data)),
	}}, nil
}

// ==================== 公开下载 ====================

// PublicControllerV1 无需登录的公开接口
type PublicControllerV1 struct{}

// NewPublicV1 创建公开接口控制器
func NewPublicV1() *PublicControllerV1 {
	return &PublicControllerV1{}
}

// serveLatestApk 输出最新版本 APK 文件流
func serveLatestApk(ctx context.Context) error {
	item, err := service.App().Current(ctx)
	if err != nil {
		return err
	}
	filePath := strings.TrimSpace(item.FilePath)
	if filePath == "" {
		return gerror.New("安装包文件不存在")
	}
	var content []byte
	if strings.HasPrefix(filePath, "http://") || strings.HasPrefix(filePath, "https://") {
		content = g.Client().GetBytes(ctx, filePath)
	} else {
		local := filepath.Join("resource", "public", strings.TrimLeft(filePath, "/"))
		content = gfile.GetBytes(local)
	}
	if len(content) == 0 {
		return gerror.New("安装包文件不存在")
	}
	r := ghttp.RequestFromCtx(ctx)
	if r == nil {
		return gerror.New("请求上下文异常")
	}
	name := "xygo-" + item.VersionName + ".apk"
	r.Response.Header().Set("Content-Type", "application/vnd.android.package-archive")
	r.Response.Header().Set("Content-Disposition", "attachment; filename=\""+name+"\"")
	r.Response.Write(content)
	return nil
}

// AppVersionGetLatestAdmin 后台路径下载最新 APK（AdminAuth 白名单放行，无需登录）
func (c *ControllerV1) AppVersionGetLatestAdmin(ctx context.Context, req *appapi.AppVersionGetLatestAdminReq) (res *appapi.AppVersionGetLatestAdminRes, err error) {
	if err = serveLatestApk(ctx); err != nil {
		return nil, err
	}
	return &appapi.AppVersionGetLatestAdminRes{}, nil
}

// AppVersionGetLatest 直接返回最新版本 APK 文件流（公开路径）
func (c *PublicControllerV1) AppVersionGetLatest(ctx context.Context, req *appapi.AppVersionGetLatestReq) (res *appapi.AppVersionGetLatestRes, err error) {
	if err = serveLatestApk(ctx); err != nil {
		return nil, err
	}
	return &appapi.AppVersionGetLatestRes{}, nil
}
