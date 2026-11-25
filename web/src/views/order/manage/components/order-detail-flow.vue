<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 详情弹窗 · 流程记录 -->
<template>
  <div v-loading="loading" class="order-flow">
    <template v-if="list.length">
      <OrderFlowItem v-for="item in list" :key="item.id" :item="item" />
    </template>
    <ElEmpty v-else-if="!loading" description="暂无流程记录" />
  </div>
</template>

<script setup lang="ts">
  import { fetchOrderFlow } from '@/api/order/manage'
  import type { OrderFlowItem as FlowItem } from '@/api/order/types'
  import OrderFlowItem from './order-flow-item.vue'

  const props = defineProps<{ orderId: string }>()
  const list = ref<FlowItem[]>([])
  const loading = ref(false)

  async function load() {
    if (!props.orderId) return
    loading.value = true
    try {
      const res = await fetchOrderFlow(props.orderId)
      list.value = res?.list || []
    } finally {
      loading.value = false
    }
  }

  watch(
    () => props.orderId,
    () => load(),
    { immediate: true }
  )
</script>

<style lang="scss" scoped>
  .order-flow {
    max-height: 60vh;
    overflow-y: auto;
    padding: 4px 8px 0;
  }
</style>
