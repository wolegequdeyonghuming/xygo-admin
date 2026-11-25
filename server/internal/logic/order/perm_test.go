package order

import (
	"testing"

	of "xygo/internal/consts/orderflow"
)

func TestParseStatusFilter(t *testing.T) {
	cases := map[string]int{
		"":            0,
		"20,30,90":    3,
		" 20 , 30 ":   2,
		"abc":         0,
		"20,abc,30":   2,
	}
	for raw, want := range cases {
		got := ParseStatusFilter(raw)
		if len(got) != want {
			t.Fatalf("解析 %q 期望 %d 项，实际 %d 项", raw, want, len(got))
		}
	}
}

func TestMatchScope(t *testing.T) {
	cfg := &PermConfig{
		Perms: map[string]map[string]bool{
			"telemarketer": {"record": true},
			"agent":        {"appoint": true},
			"dispatcher":   {"dispatch": true},
		},
		Scopes: map[string]ScopeRule{
			"telemarketer": {ScopeType: of.ScopeOwnRecord},
			"dispatcher":   {ScopeType: of.ScopeAll},
			"agent":        {ScopeType: of.ScopeOwnAgent, Statuses: []int{20, 30, 90}},
		},
	}

	if !cfg.MatchScope("telemarketer", 8, 10, 8, 0) {
		t.Fatal("话务员应能看到自己录的单")
	}
	if cfg.MatchScope("telemarketer", 9, 10, 8, 0) {
		t.Fatal("话务员不应看到别人录的单")
	}
	if !cfg.MatchScope("dispatcher", 12, 10, 8, 0) {
		t.Fatal("派单员应能看到全部订单")
	}
	if !cfg.MatchScope("agent", 9, 20, 8, 9) {
		t.Fatal("收单员应能看到派给自己的待预约单")
	}
	if cfg.MatchScope("agent", 9, 40, 8, 9) {
		t.Fatal("收单员不应看到退回话务员的单")
	}
	if cfg.MatchScope("agent", 9, 20, 8, 11) {
		t.Fatal("收单员不应看到派给别人的单")
	}
	if cfg.MatchScope("agent", 9, 90, 8, 9) != true {
		t.Fatal("收单员应能看到自己已完成的单")
	}

	if !cfg.CanDo("telemarketer", of.PermRecord) {
		t.Fatal("话务员应可录单")
	}
	if cfg.CanDo("agent", of.PermRecord) {
		t.Fatal("收单员不应可录单")
	}
	if !cfg.CanDo("admin", of.PermAdminEdit) {
		t.Fatal("管理员不受配置限制")
	}
	if cfg.CanDo("unknown", of.PermRecord) {
		t.Fatal("未配置角色不应有任何权限")
	}
}

func TestScopeOfDefaultDeny(t *testing.T) {
	cfg := &PermConfig{Perms: map[string]map[string]bool{}, Scopes: map[string]ScopeRule{}}
	rule := cfg.ScopeOf("unknown")
	if rule.ScopeType != "none" {
		t.Fatalf("未配置角色应为 none，实际 %s", rule.ScopeType)
	}
}
