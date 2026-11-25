<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 流程记录单块 -->
<template>
  <div class="flow-item">
    <div class="flow-dot" :class="dotClass"></div>
    <div class="flow-body">
      <div class="flow-title">
        <span class="flow-action">{{ item.actionName || item.action }}</span>
        <span class="flow-meta">{{ item.operatorName || '—' }}</span>
        <span class="flow-meta">{{ formatTimestamp(item.createdAt) }}</span>
        <ElTag v-if="resultText" size="small" :type="resultType" class="ml-1">{{ resultText }}</ElTag>
      </div>
      <div v-if="item.remark" class="flow-remark">{{ item.remark }}</div>
      <div v-if="payloadEntries.length" class="flow-payload">
        <ElCollapse>
          <ElCollapseItem title="字段明细" name="1">
            <ElDescriptions :column="2" size="small" border>
              <ElDescriptionsItem v-for="[k, v] in payloadEntries" :key="k" :label="k">{{ v }}</ElDescriptionsItem>
            </ElDescriptions>
          </ElCollapseItem>
        </ElCollapse>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
  import { formatTimestamp } from '@/utils/time'
  import type { OrderFlowItem } from '@/api/order/types'
  import { APPOINT_RESULT_NAME, VISIT_RESULT_NAME } from '../constants'

  const props = defineProps<{ item: OrderFlowItem }>()

  const dotClass = computed(() => {
    const a = props.item.action
    if (a === 'delete') return 'is-danger'
    if (a === 'reconnect' || a === 'reopen') return 'is-primary'
    if (a === 'admin.edit') return 'is-warning'
    if (a === 'appoint' || a === 'visit') return 'is-success'
    return ''
  })

  const payload = computed<Record<string, any>>(() => {
    if (!props.item.payload) return {}
    try {
      return JSON.parse(props.item.payload)
    } catch {
      return {}
    }
  })

  const resultText = computed(() => {
    if (props.item.action === 'appoint') {
      const v = Number(payload.value.appoint_result)
      return APPOINT_RESULT_NAME[v] || ''
    }
    if (props.item.action === 'visit') {
      const v = Number(payload.value.visit_result)
      return VISIT_RESULT_NAME[v] || ''
    }
    return ''
  })

  const resultType = computed(() => {
    if (props.item.action === 'appoint') {
      return Number(payload.value.appoint_result) === 1 ? 'success' : 'danger'
    }
    if (props.item.action === 'visit') {
      return Number(payload.value.visit_result) === 1 ? 'success' : 'danger'
    }
    return 'info'
  })

  const payloadEntries = computed<[string, any][]>(() => {
    const entries = Object.entries(payload.value).filter(([, v]) => v !== '' && v !== null && v !== undefined)
    return entries
  })
</script>

<style lang="scss" scoped>
  .flow-item {
    position: relative;
    display: flex;
    gap: 12px;
    padding-bottom: 18px;
  }
  .flow-dot {
    width: 10px;
    height: 10px;
    margin-top: 6px;
    flex-shrink: 0;
    border-radius: 50%;
    background: var(--el-color-info);
    &.is-primary { background: var(--el-color-primary); }
    &.is-success { background: var(--el-color-success); }
    &.is-warning { background: var(--el-color-warning); }
    &.is-danger { background: var(--el-color-danger); }
  }
  .flow-body {
    flex: 1;
    min-width: 0;
    border-bottom: 1px dashed var(--el-border-color-lighter);
    padding-bottom: 12px;
  }
  .flow-title {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 8px;
    font-size: 14px;
  }
  .flow-action {
    font-weight: 600;
  }
  .flow-meta {
    color: var(--el-text-color-secondary);
    font-size: 12px;
  }
  .flow-remark {
    margin-top: 6px;
    color: var(--el-text-color-regular);
    font-size: 13px;
    white-space: pre-wrap;
  }
  .flow-payload {
    margin-top: 8px;
  }
</style>
