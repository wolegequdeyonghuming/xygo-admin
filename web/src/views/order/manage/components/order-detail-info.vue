<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 详情弹窗 · 订单详情 -->
<template>
  <div class="order-detail-info">
    <ElDescriptions title="基础资料" :column="2" border size="small">
      <ElDescriptionsItem label="排单日期">{{ formatDate(detail?.scheduleDate) }}</ElDescriptionsItem>
      <ElDescriptionsItem label="客户姓名">{{ detail?.customerName || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="可联系时间">{{ detail?.availableTimeDesc || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="区域">{{ detail?.areaLabel || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="安装地址" :span="2">{{ detail?.installAddress || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="联系电话">{{ detail?.contactPhone || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="预约业务">{{ detail?.businessType || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="到期时间">{{ detail?.expiryDate || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="主卡号码">{{ detail?.primaryTelNo || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <ElDescriptions title="归属信息" :column="2" border size="small">
      <ElDescriptionsItem label="录单话务员">{{ detail?.telemarketerName || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="最近派单员">{{ dispatcherName }}</ElDescriptionsItem>
      <ElDescriptionsItem label="当前收单员">{{ detail?.agentName || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="当前责任人">{{ detail?.handlerName || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <ElDescriptions title="预约信息" :column="2" border size="small">
      <ElDescriptionsItem label="预约结果">{{ APPOINT_RESULT_NAME[detail?.appointResult || 0] || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="预约上门时间">{{ formatDate(detail?.appointTime) }}</ElDescriptionsItem>
      <ElDescriptionsItem label="预约情况" :span="2">{{ detail?.appointDesc || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <ElDescriptions title="上门信息" :column="3" border size="small">
      <ElDescriptionsItem label="上门结果">{{ VISIT_RESULT_NAME[detail?.visitResult || 0] || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="上门日期">{{ formatDate(detail?.visitDate) }}</ElDescriptionsItem>
      <ElDescriptionsItem label="未成交原因">{{ detail?.visitFailReason || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="成交业务">{{ detail?.dealtBusinessType || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="携转情况">{{ detail?.portingStatus || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="客户实际姓名">{{ detail?.customerRealName || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="身份证号">{{ detail?.customerIdNumber || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="实缴额度">{{ detail?.paidAmount ?? '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="是否乡下单">{{ detail?.isRuralOrder ? '是' : '否' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="新开号码">{{ detail?.newPhoneNo || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="终端串码">{{ detail?.deviceSerial || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="宽带账号">{{ detail?.broadbandAccount || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="是否完工">{{ detail?.isCompleted ? '已完工' : '未完工' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="话补">{{ detail?.subsidyAmount ?? '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="工号">{{ detail?.agencyNo || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="是否纯新增">{{ detail?.isNew || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="附件" :span="2">{{ detail?.attachmentId || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <ElDescriptions v-if="showFollow" title="待跟进信息" :column="2" border size="small">
      <ElDescriptionsItem label="跟进原因" :span="2">{{ detail?.archiveReason || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="备注" :span="2">{{ detail?.archiveRemark || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <ElDescriptions v-if="showClosed" title="未成交信息" :column="2" border size="small">
      <ElDescriptionsItem label="未成交原因" :span="2">{{ detail?.archiveReason || '-' }}</ElDescriptionsItem>
      <ElDescriptionsItem label="备注" :span="2">{{ detail?.archiveRemark || '-' }}</ElDescriptionsItem>
    </ElDescriptions>

    <OrderComment :order-id="orderId" />
  </div>
</template>

<script setup lang="ts">
  import type { OrderDetail } from '@/api/order/types'
  import { APPOINT_RESULT_NAME, ORDER_STATUS, VISIT_RESULT_NAME } from '../constants'
  import OrderComment from './order-comment.vue'

  const props = defineProps<{ detail: OrderDetail | null; orderId: string }>()

  const showFollow = computed(() => props.detail?.orderStatus === ORDER_STATUS.PENDING_FOLLOW)
  const showClosed = computed(() => props.detail?.orderStatus === ORDER_STATUS.CLOSED)
  const dispatcherName = computed(() => props.detail?.dispatcherName || '-')

  function formatDate(v?: string | null) {
    if (!v) return '-'
    return String(v).replace('T', ' ').slice(0, 19)
  }
</script>

<style lang="scss" scoped>
  .order-detail-info {
    max-height: 60vh;
    overflow-y: auto;
    padding-right: 6px;
    :deep(.el-descriptions) {
      margin-bottom: 14px;
    }
  }
</style>