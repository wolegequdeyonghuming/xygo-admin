package main

import (
	"context"
	"fmt"
	"os"
	"path/filepath"

	_ "github.com/gogf/gf/contrib/drivers/mysql/v2"

	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/os/gcfg"
)

func init() {
	if abs, err := filepath.Abs("manifest/config/config.yaml"); err == nil {
		if _, statErr := os.Stat(abs); statErr == nil {
			g.Cfg().GetAdapter().(*gcfg.AdapterFile).SetPath(filepath.Dir(abs))
		}
	}
}

type roleRow struct {
	Id   int64  `json:"id"`
	Name string `json:"name"`
	Key  string `json:"key"`
}

type menuRow struct {
	Id       int64  `json:"id"`
	ParentId int64  `json:"parent_id"`
	Type     int    `json:"type"`
	Title    string `json:"title"`
	Path     string `json:"path"`
	Component string `json:"component"`
	Perms    string `json:"perms"`
}

type userRoleRow struct {
	UserId   int64  `json:"user_id"`
	Username string `json:"username"`
	RoleId   int64  `json:"role_id"`
	Key      string `json:"key"`
}

func main() {
	ctx := context.Background()
	db := g.DB()

	fmt.Println("== new tables ==")
	for _, t := range []string{"xy_order", "xy_order_flow", "xy_order_comment", "xy_order_perm", "xy_order_scope", "xy_order_export_template", "xy_order_notify_rule"} {
		one, _ := db.GetOne(ctx, "SELECT COUNT(*) AS n FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ?", t)
		fmt.Printf("  %s exists=%v\n", t, one["n"])
	}

	fmt.Println("== roles ==")
	var roles []roleRow
	_ = db.Model("xy_admin_role").Fields("id,name,key").OrderAsc("id").Scan(&roles)
	for _, r := range roles {
		fmt.Printf("  %d\t%s\t%s\n", r.Id, r.Name, r.Key)
	}

	fmt.Println("== user_role ==")
	var ur []userRoleRow
	_ = db.Model("xy_admin_user_role aur").LeftJoin("xy_admin_user u", "u.id=aur.user_id").LeftJoin("xy_admin_role r", "r.id=aur.role_id").
		Fields("aur.user_id, u.username, aur.role_id, r.key").OrderAsc("aur.user_id").Scan(&ur)
	for _, r := range ur {
		fmt.Printf("  user=%d\t%s\trole=%d\t%s\n", r.UserId, r.Username, r.RoleId, r.Key)
	}

	fmt.Println("== menus ==")
	var menus []menuRow
	_ = db.Model("xy_admin_menu").Fields("id,parent_id,type,title,path,component,perms").Where("id >= ?", 9000).OrderAsc("id").Scan(&menus)
	for _, m := range menus {
		fmt.Printf("  id=%d parent=%d type=%d\t%s\t%s\t%s\n", m.Id, m.ParentId, m.Type, m.Title, m.Path, m.Component)
	}

	c1, _ := db.Model("xy_order_scope").Count()
	c2, _ := db.Model("xy_order_perm").Count()
	c3, _ := db.Model("xy_order_notify_rule").Count()
	c4, _ := db.Model("xy_admin_menu").Where("path LIKE ?", "%biz-order%").Count()
	fmt.Printf("scope=%d perm=%d notify=%d oldOrderMenus=%d\n", c1, c2, c3, c4)

	fmt.Println("== dict ==")
	var dict []struct {
		Id    int64  `json:"id"`
		Value string `json:"value"`
		Label string `json:"label"`
		Sort  int    `json:"sort"`
	}
	_ = db.Model("xy_sys_dict_data d").LeftJoin("xy_sys_dict_type t", "t.id=d.dict_type_id").Fields("d.id,d.value,d.label,d.sort").Where("t.type", "order_status").OrderAsc("d.sort").Scan(&dict)
	for _, d := range dict {
		fmt.Printf("  id=%d\tvalue=%s\tlabel=%s\n", d.Id, d.Value, d.Label)
	}

	println("== recent notices ==")
	type noticeRow struct {
		Id         int64  `json:"id"`
		ReceiverId int64  `json:"receiver_id"`
		Title      string `json:"title"`
		BizType    string `json:"biz_type"`
		BizId      int64  `json:"biz_id"`
		Link       string `json:"link"`
	}
	var notices []noticeRow
	_ = db.Model("xy_admin_notice").Fields("id,receiver_id,title,biz_type,biz_id,link").OrderDesc("id").Limit(5).Scan(&notices)
	for _, n := range notices {
		fmt.Printf("  id=%d receiver=%d title=%s biz=%s/%d link=%s\n", n.Id, n.ReceiverId, n.Title, n.BizType, n.BizId, n.Link)
	}

	fmt.Println("== order menus anywhere ==")
	var orderMenus []menuRow
	_ = db.Model("xy_admin_menu").Fields("id,parent_id,type,title,path,component,perms").Where("title LIKE ? OR component LIKE ? OR path LIKE ?", "%订单%", "%order%", "%order%").OrderAsc("id").Scan(&orderMenus)
	for _, m := range orderMenus {
		fmt.Printf("  id=%d parent=%d type=%d\t%s\t%s\t%s\n", m.Id, m.ParentId, m.Type, m.Title, m.Path, m.Component)
	}
}
