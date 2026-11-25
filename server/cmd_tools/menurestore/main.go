package main

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	_ "github.com/gogf/gf/contrib/drivers/mysql/v2"

	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/os/gcfg"
	"github.com/gogf/gf/v2/os/gfile"
)

func main() {
	ctx := context.Background()
	if abs, err := filepath.Abs("manifest/config/config.yaml"); err == nil {
		if _, statErr := os.Stat(abs); statErr == nil {
			g.Cfg().GetAdapter().(*gcfg.AdapterFile).SetPath(filepath.Dir(abs))
		}
	}
	db := g.DB()

	dumpPath := filepath.Join("..", "sql_install", "mysql_install.sql")
	if !gfile.Exists(dumpPath) {
		dumpPath = filepath.Join("sql_install", "mysql_install.sql")
	}
	content := gfile.GetContents(dumpPath)
	if content == "" {
		fmt.Println("找不到安装包 SQL:", dumpPath)
		return
	}
	const marker = "INSERT INTO `xy_admin_menu`"
	start := strings.Index(content, marker)
	if start < 0 {
		fmt.Println("安装包里没有找到菜单数据")
		return
	}
	rest := content[start:]
	lines := strings.Split(rest, "\n")
	stmtLines := make([]string, 0, len(lines))
	for _, line := range lines {
		stmtLines = append(stmtLines, line)
		if strings.HasSuffix(strings.TrimSpace(line), ";") {
			break
		}
	}
	stmt := strings.Join(stmtLines, "\n")
	stmt = strings.Replace(stmt, marker, "INSERT IGNORE INTO `xy_admin_menu`", 1)

	if _, err := db.Exec(ctx, stmt); err != nil {
		fmt.Println("恢复菜单失败:", err)
		return
	}

	before, _ := db.Model("xy_admin_menu").Count()
	fmt.Printf("菜单恢复完成，当前共 %d 条\n", before)

	// 重新删除旧订单菜单及其子节点
	var legacyIds []int64
	_ = db.Model("xy_admin_menu").Fields("id").Where("id <> 9001").Where("(path = '/order' OR name LIKE 'BizOrder%' OR title LIKE '%订单主表%')").Scan(&legacyIds)
	if len(legacyIds) > 0 {
		var children []int64
		_ = db.Model("xy_admin_menu").Fields("id").WhereIn("parent_id", legacyIds).Scan(&children)
		all := append(legacyIds, children...)
		_, _ = db.Model("xy_admin_role_menu").WhereIn("menu_id", all).Delete()
		_, _ = db.Model("xy_admin_menu").WhereIn("id", all).Delete()
		fmt.Printf("清理旧订单菜单 %d 条\n", len(all))
	}
	after, _ := db.Model("xy_admin_menu").Count()
	fmt.Printf("清理后共 %d 条\n", after)
}
