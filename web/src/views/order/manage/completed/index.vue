<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 已完成订单 -->
<template>
  <div class="order-page art-full-height">
    <OrderListPage ref="listRef" :statuses="[90]" lock-status @record="onRecord" @detail="onDetail" @action="onAction" />
  </div>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import type { OrderListItem } from '@/api/order/types'
  import OrderListPage from '../components/order-list-page.vue'

  defineOptions({ name: 'OrderCompleted' })

  const listRef = ref()

  function onRecord() {
    ElMessage.info('录单弹窗将在下一步接入')
  }

  function onDetail(_row: OrderListItem) {
    ElMessage.info('订单详情弹窗将在下一步接入')
  }

  function onAction(code: string, _row: OrderListItem) {
    ElMessage.info(`${code} 操作弹窗将在下一步接入`)
  }
</script>
