<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 派单弹窗，含派单看板 -->
<template>
  <ElDialog v-model="visible" :title="mode === 'reassign' ? '改派' : '派单'" width="980" destroy-on-close>
    <div v-loading="loading" class="dispatch-board">
      <div class="agent-list">
        <div
          v-for="agent in board"
          :key="agent.agentId"
          class="agent-item"
          :class="{ active: selectedAgent === agent.agentId, current: agent.agentId === currentAgentId }"
          @click="selectedAgent = agent.agentId"
        >
          <span class="agent-name">{{ agent.agentName }}</span>
          <span class="agent-count">{{ agent.pendingCount }} 单</span>
        </div>
        <ElEmpty v-if="!board.length && !loading" description="没有可选的收单员" :image-size="60" />
      </div>
      <div class="agent-orders">
        <div class="orders-title">{{ selectedAgentName }} 手头订单</div>
        <ElTable :data="selectedOrders" size="small" height="360" border>
          <ElTableColumn prop="orderNo" label="订单编号" width="150" />
          <ElTableColumn prop="customerName" label="客户" width="100" />
          <ElTableColumn prop="statusName" label="状态" width="90" />
          <ElTableColumn label="预约上门时间" width="150">
            <template #default="{ row }">{{ formatDate(row.appointTime) }}</template>
          </ElTableColumn>
          <ElTableColumn label="上门日期" width="120">
            <template #default="{ row }">{{ formatDate(row.visitDate) }}</template>
          </ElTableColumn>
          <ElTableColumn prop="areaLabel" label="区域" />
        </ElTable>
      </div>
    </div>
    <template #footer>
      <ElButton @click="visible = false">取消</ElButton>
      <ElButton type="primary" :loading="saving" :disabled="!selectedAgent" @click="handleSubmit">
        {{ mode === 'reassign' ? '确认改派' : '确认派单' }}
      </ElButton>
    </template>
  </ElDialog>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { dispatchOrder, fetchDispatchBoard, reassignOrder } from '@/api/order/manage'
  import type { BoardAgent, OrderDetail } from '@/api/order/types'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null; mode?: 'dispatch' | 'reassign' }>()
  const emit = defineEmits<{ submitted: [] }>()

  const board = ref<BoardAgent[]>([])
  const loading = ref(false)
  const saving = ref(false)
  const selectedAgent = ref<number>(0)

  const currentAgentId = computed(() => props.order?.agentId || 0)
  const selectedOrders = computed(() => board.value.find((a) => a.agentId === selectedAgent.value)?.orders || [])
  const selectedAgentName = computed(() => board.value.find((a) => a.agentId === selectedAgent.value)?.agentName || '收单员')

  async function load() {
    loading.value = true
    try {
      const res = await fetchDispatchBoard()
      board.value = res?.list || []
      if (props.order?.agentId) {
        selectedAgent.value = props.order.agentId
      } else if (board.value.length) {
        const firstWithOrders = board.value.find((a) => a.pendingCount > 0) || board.value[0]
        selectedAgent.value = firstWithOrders.agentId
      }
    } finally {
      loading.value = false
    }
  }

  async function handleSubmit() {
    if (!selectedAgent.value || saving.value) return
    saving.value = true
    try {
      const payload = { id: props.order?.id || '', agentId: selectedAgent.value }
      if (props.mode === 'reassign') {
        await reassignOrder(payload)
        ElMessage.success('已改派')
      } else {
        await dispatchOrder(payload)
        ElMessage.success('已派单')
      }
      visible.value = false
      emit('submitted')
    } finally {
      saving.value = false
    }
  }

  function formatDate(v?: string | null) {
    if (!v) return '—'
    return String(v).replace('T', ' ').slice(0, 16)
  }

  watch(
    () => visible.value,
    (v) => {
      if (v) {
        selectedAgent.value = 0
        load()
      }
    }
  )
</script>

<style lang="scss" scoped>
  .dispatch-board {
    display: flex;
    gap: 16px;
    min-height: 380px;
  }
  .agent-list {
    width: 220px;
    border-right: 1px solid var(--el-border-color-lighter);
    padding-right: 12px;
    overflow-y: auto;
    max-height: 400px;
  }
  .agent-item {
    display: flex;
    justify-content: space-between;
    padding: 8px 10px;
    border-radius: 6px;
    cursor: pointer;
    margin-bottom: 6px;
    &.active { background: var(--el-color-primary-light-9); color: var(--el-color-primary); }
    &.current .agent-name::after { content: ' 当前'; font-size: 12px; color: var(--el-text-color-secondary); }
  }
  .agent-count { color: var(--el-text-color-secondary); font-size: 12px; }
  .agent-orders { flex: 1; min-width: 0; }
  .orders-title { font-weight: 600; margin-bottom: 8px; }
</style>
