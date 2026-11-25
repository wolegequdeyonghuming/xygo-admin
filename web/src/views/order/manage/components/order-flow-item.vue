<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 流程记录，手风琴标题为一行摘要，展开看字段明细 -->
<template>
  <ElCollapse class="flow-collapse">
    <ElCollapseItem :name="item.id">
      <template #title>
        <span class="flow-title">
          <span class="dot" :class="dotClass"></span>
          <span class="action">【{{ item.actionName || item.action }}】</span>
          <span class="operator">{{ item.operatorName || '-' }}</span>
          <span class="time">{{ formatTimestamp(item.createdAt) }}</span>
          <span class="status">{{ statusName }}</span>
        </span>
      </template>
      <div class="flow-body">
        <ElDescriptions v-if="entries.length" :column="2" size="small" border>
          <ElDescriptionsItem v-for="[label, value] in entries" :key="label" :label="label">{{ value }}</ElDescriptionsItem>
        </ElDescriptions>
        <div v-else class="empty">无字段明细</div>
        <div v-if="item.remark" class="remark">备注：{{ item.remark }}</div>
      </div>
    </ElCollapseItem>
  </ElCollapse>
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

  const FIELD_LABEL: Record<string, string> = {
    agent_id: '收单员',
    area: '区域',
    appoint_result: '预约结果',
    appoint_time: '预约上门时间',
    appoint_desc: '预约情况',
    visit_result: '上门结果',
    visit_date: '上门日期',
    visit_fail_reason: '未成交原因',
    archive_reason: '原因',
    archive_remark: '备注',
    outcome: '处理结果',
    status: '订单状态',
    order_status: '订单状态',
    customer_name: '客户姓名',
    available_time_desc: '可联系时间',
    install_address: '安装地址',
    contact_phone: '联系电话',
    business_type: '预约业务',
    expiry_date: '到期时间',
    primary_tel_no: '主卡号码',
    schedule_date: '排单日期',
    remark: '备注',
    has_appoint: '是否已预约',
    paid_amount: '实缴额度',
    is_rural_order: '是否乡下单',
    new_phone_no: '新开号码',
    device_serial: '终端串码',
    broadband_account: '宽带账号',
    is_completed: '是否完工',
    subsidy_amount: '话补',
    agency_no: '工号',
    is_new: '是否纯新增',
    customer_real_name: '客户实际姓名',
    customer_id_number: '身份证号',
    dealt_business_type: '成交业务',
    porting_status: '携转情况',
    attachment_id: '附件'
  }

  const OUTCOME_LABEL: Record<string, string> = {
    close: '未成交',
    follow: '待跟进',
    reschedule: '二次排单'
  }

  function formatValue(key: string, value: any): string {
    if (value === null || value === undefined || value === '') return '-'
    if (key === 'appoint_result') return Number(value) === 1 ? '成功' : Number(value) === 2 ? '失败' : '-'
    if (key === 'visit_result') return Number(value) === 1 ? '成交' : Number(value) === 2 ? '未成交' : '-'
    if (key === 'outcome') return OUTCOME_LABEL[String(value)] || String(value)
    if (key === 'status' || key === 'order_status') return ORDER_STATUS_NAME[Number(value)] || String(value)
    if (key === 'area') return Number(value) === 0 ? '无' : String(value)
    if (key === 'has_appoint') return Number(value) === 1 ? '是' : '否'
    if (key === 'is_rural_order') return Number(value) === 1 ? '是' : '否'
    if (key === 'is_completed') return Number(value) === 1 ? '已完工' : '未完工'
    return String(value)
  }

  const entries = computed<[string, string][]>(() => {
    if (!props.item.payload) return []
    let data: Record<string, any> = {}
    try {
      data = JSON.parse(props.item.payload)
    } catch {
      return []
    }
    const result: [string, string][] = []
    for (const [key, value] of Object.entries(data)) {
      if (value === null || value === undefined || value === '') continue
      const label = FIELD_LABEL[key] || key
      result.push([label, formatValue(key, value)])
    }
    return result
  })
</script>

<style lang="scss" scoped>
  .flow-collapse {
    border-top: 1px solid var(--el-border-color-lighter);
    :deep(.el-collapse-item__header) { padding-left: 4px; }
    :deep(.el-collapse-item__content) { padding-bottom: 12px; }
  }
  .flow-title {
    display: inline-flex;
    align-items: center;
    gap: 10px;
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
  .remark { margin-top: 8px; color: var(--el-text-color-regular); font-size: 13px; }
  .empty { color: var(--el-text-color-secondary); font-size: 13px; }
</style>