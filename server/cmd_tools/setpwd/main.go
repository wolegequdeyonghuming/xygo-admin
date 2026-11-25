package main

import (
	"context"
	"fmt"
	"os"
	"path/filepath"

	_ "github.com/gogf/gf/contrib/drivers/mysql/v2"

	"github.com/gogf/gf/v2/crypto/gmd5"
	"github.com/gogf/gf/v2/frame/g"
	"github.com/gogf/gf/v2/os/gcfg"
)

func main() {
	ctx := context.Background()
	if abs, err := filepath.Abs("manifest/config/config.yaml"); err == nil {
		if _, statErr := os.Stat(abs); statErr == nil {
			g.Cfg().GetAdapter().(*gcfg.AdapterFile).SetPath(filepath.Dir(abs))
		}
	}
	db := g.DB()
	salt := "abc123"
	password := gmd5.MustEncryptString("123456" + salt)
	_, err := db.Exec(ctx, "UPDATE xy_admin_user SET password = ?, salt = ? WHERE id IN (15, 16)", password, salt)
	if err != nil {
		fmt.Println("err:", err)
		return
	}
	fmt.Println("reset ok, md5:", password)
}