<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单详情弹窗 -->
<template>
  <ElDialog v-model="visible" title="订单详情" width="1100" top="6vh" destroy-on-close>
    <div v-loading="loading" class="detail-dialog">
      <div v-if="detail" class="detail-header">
        <div class="left">
          <span class="order-no">{{ detail.orderNo }}</span>
          <OrderStatusTag :status="detail.orderStatus" />
          <span class="customer">{{ detail.customerName }}</span>
          <span class="phone">{{ detail.contactPhone }}</span>
        </div>
        <div class="right">
          <ElButton
            v-for="action in enabledActions"
            :key="action.code"
            :type="action.code === 'delete' ? 'danger' : 'primary'"
            link
            @click="emit('action', action.code, detail)"
          >
            {{ action.label || ACTION_LABEL[action.code] || action.code }}
          </ElButton>
        </div>
      </div>

      <ElTabs v-model="activeTab" class="detail-tabs" @tab-change="handleTabChange">
        <ElTabPane label="订单详情" name="info">
          <OrderDetailInfo :detail="detail" :order-id="orderId" />
        </ElTabPane>
        <ElTabPane label="流程记录" name="flow">
          <OrderDetailFlow v-if="flowLoaded" :order-id="orderId" />
        </ElTabPane>
      </ElTabs>
    </div>
  </ElDialog>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { fetchOrderDetail } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'
  import { ACTION_LABEL, ACTION_ORDER } from '../constants'
  import OrderStatusTag from './order-status-tag.vue'
  import OrderDetailInfo from './order-detail-info.vue'
  import OrderDetailFlow from './order-detail-flow.vue'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ orderId: string }>()
  const emit = defineEmits<{ action: [code: string, row: OrderDetail] }>()

  const detail = ref<OrderDetail | null>(null)
  const loading = ref(false)
  const activeTab = ref('info')
  const flowLoaded = ref(false)

  const enabledActions = computed(() => {
    const actions = (detail.value?.actions || []).filter((a) => a.enabled)
    return actions.sort((a, b) => ACTION_ORDER.indexOf(a.code) - ACTION_ORDER.indexOf(b.code))
  })

  async function load() {
    if (!props.orderId) return
    loading.value = true
    try {
      detail.value = await fetchOrderDetail(props.orderId)
    } catch (e: any) {
      ElMessage.error(e?.message || '订单不存在或无权查看')
      visible.value = false
    } finally {
      loading.value = false
    }
  }

  function handleTabChange(name: string | number) {
    if (name === 'flow') flowLoaded.value = true
  }

  watch(
    () => visible.value,
    (v) => {
      if (v) {
        activeTab.value = 'info'
        flowLoaded.value = false
        load()
      }
    }
  )

  defineExpose({ reload: load })
</script>

<style lang="scss" scoped>
  .detail-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    margin-bottom: 8px;
    .left { display: flex; align-items: center; gap: 10px; }
    .order-no { font-weight: 600; font-size: 15px; }
    .customer { font-weight: 500; }
    .phone { color: var(--el-text-color-secondary); }
  }
  .detail-tabs {
    :deep(.el-tabs__content) { overflow: visible; }
  }
</style>
