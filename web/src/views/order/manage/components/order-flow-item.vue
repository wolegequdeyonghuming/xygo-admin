<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 流程记录单行 -->
<template>
  <div class="flow-line">
    <span class="dot" :class="dotClass"></span>
    <span class="action">【{{ item.actionName || item.action }}】</span>
    <span class="operator">{{ item.operatorName || '-' }}</span>
    <span class="time">{{ formatTimestamp(item.createdAt) }}</span>
    <span class="status">{{ statusName }}</span>
    <span v-if="item.remark" class="remark">{{ item.remark }}</span>
  </div>
</template>

<script setup lang="ts">
  import { formatTimestamp } from '@/utils/time'
  import type { OrderFlowItem } from '@/api/order/types'
  import { ORDER_STATUS_NAME } from '../constants'

  const props = defineProps<{ item: OrderFlowItem }>()
  const statusName = computed(() => ORDER_STATUS_NAME[props.item.toStatus] || '')
  const dotClass = computed(() => {
    const a = props.item.action
    if (a === 'delete') return 'is-danger'
    if (a === 'admin.edit') return 'is-warning'
    if (a === 'appoint' || a === 'visit') return 'is-success'
    return ''
  })
</script>

<style lang="scss" scoped>
  .flow-line {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 10px;
    padding: 10px 4px;
    border-bottom: 1px dashed var(--el-border-color-lighter);
    font-size: 13px;
  }
  .dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: var(--el-color-info);
    &.is-success { background: var(--el-color-success); }
    &.is-warning { background: var(--el-color-warning); }
    &.is-danger { background: var(--el-color-danger); }
  }
  .action { font-weight: 600; }
  .operator, .time, .status { color: var(--el-text-color-secondary); }
  .remark { flex-basis: 100%; color: var(--el-text-color-regular); padding-left: 18px; }
</style>
