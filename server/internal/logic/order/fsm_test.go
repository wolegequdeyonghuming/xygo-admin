package order

import (
	"testing"

	of "xygo/internal/consts/orderflow"
)

func TestValidateTransition(t *testing.T) {
	cases := []struct {
		name   string
		action string
		status int
		result int
		want   int
		ok     bool
	}{
		{"派单", of.ActionDispatch, of.StatusPendingDispatch, 0, of.StatusPendingAppoint, true},
		{"改派", of.ActionReassign, of.StatusPendingAppoint, 0, of.StatusPendingAppoint, true},
		{"预约成功", of.ActionAppoint, of.StatusPendingAppoint, 1, of.StatusPendingVisit, true},
		{"预约失败", of.ActionAppoint, of.StatusPendingAppoint, 2, of.StatusPendingHandle, true},
		{"预约暂存", of.ActionAppoint, of.StatusPendingAppoint, 0, of.StatusPendingAppoint, true},
		{"上门成交", of.ActionVisit, of.StatusPendingVisit, 1, of.StatusCompleted, true},
		{"上门未成交", of.ActionVisit, of.StatusPendingVisit, 2, of.StatusPendingHandle, true},
		{"完工编辑", of.ActionVisitUpdate, of.StatusCompleted, 0, of.StatusCompleted, true},
		{"未成交", of.ActionHandleClose, of.StatusPendingHandle, 0, of.StatusClosed, true},
		{"待跟进", of.ActionHandleFollow, of.StatusPendingHandle, 0, of.StatusPendingFollow, true},
		{"二次排单", of.ActionHandleReschedule, of.StatusClosed, 0, of.StatusPendingDispatch, true},
		{"激活", of.ActionReopen, of.StatusPendingFollow, 0, of.StatusPendingDispatch, true},
		{"派单状态错", of.ActionDispatch, of.StatusPendingAppoint, 0, 0, false},
		{"上门越级", of.ActionVisit, of.StatusPendingAppoint, 1, 0, false},
		{"激活已成交", of.ActionReopen, of.StatusCompleted, 0, 0, false},
		{"未成交重复", of.ActionHandleClose, of.StatusClosed, 0, 0, false},
	}
	for _, c := range cases {
		got, err := ValidateTransition(c.action, c.status, c.result)
		if c.ok {
			if err != nil {
				t.Fatalf("%s: 期望通过，实际报错 %v", c.name, err)
			}
			if got != c.want {
				t.Fatalf("%s: 目标状态期望 %d，实际 %d", c.name, c.want, got)
			}
		} else if err == nil {
			t.Fatalf("%s: 期望拒绝，实际通过", c.name)
		}
	}
}

func TestBackToDispatch(t *testing.T) {
	if !IsBackToDispatch(of.StatusPendingDispatch) {
		t.Fatal("回到待派单应识别为回退")
	}
	if IsBackToDispatch(of.StatusPendingAppoint) {
		t.Fatal("待预约不应识别为回退")
	}
}