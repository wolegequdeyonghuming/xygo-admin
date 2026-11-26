<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单列表主体，四个入口共用 -->
<template>
  <div class="art-full-height">
    <OrderSearch v-model="searchForm" :lock-status="lockStatus" @search="handleSearch" @reset="handleReset" />

    <ElCard class="art-table-card" shadow="never">
      <ArtTableHeader v-model:columns="columnChecks" :loading="loading" @refresh="refreshData">
        <template #left>
          <ElSpace wrap>
            <ElButton v-if="canRecord && !deleted" type="primary" v-ripple @click="openRecordNew">录单</ElButton>
            <ElButton v-if="canExport && !deleted" :loading="exporting" v-ripple @click="handleExport">导出</ElButton>
          </ElSpace>
        </template>
      </ArtTableHeader>

      <ArtTable
        :loading="loading"
        :data="data"
        :columns="columns"
        :pagination="pagination"
        @pagination:size-change="handleSizeChange"
        @pagination:current-change="handleCurrentChange"
      />
    </ElCard>

    <OrderDetailDialog
      v-model:visible="detailVisible"
      :order-id="detailOrderId"
      @action="handleDetailAction"
    />

    <RecordDialog v-model:visible="recordVisible" :order="activeDetail" @submitted="refreshData" />
    <DispatchDialog v-model:visible="dispatchVisible" :order="activeDetail" :mode="dispatchMode" @submitted="refreshData" />
    <AppointDialog v-model:visible="appointVisible" :order="activeDetail" @submitted="refreshData" />
    <VisitDialog v-model:visible="visitVisible" :order="activeDetail" :mode="visitMode" @submitted="refreshData" />
    <HandleDialog v-model:visible="handleVisible" :order="activeDetail" @submitted="refreshData" />
    <EditDialog v-model:visible="editVisible" :order="activeDetail" @submitted="refreshData" />
  </div>
</template>

<script setup lang="ts">
  import { useTable } from '@/hooks/core/useTable'
  import {
    fetchOrderList,
    fetchMyPerm,
    exportOrders,
    fetchOrderDetail,
    reopenOrder,
    changeOrderArchive,
    deleteOrder
  } from '@/api/order/manage'
  import type { OrderDetail, OrderListItem } from '@/api/order/types'
  import { ElButton, ElDropdown, ElDropdownItem, ElDropdownMenu, ElMessage, ElMessageBox } from 'element-plus'
  import { formatTimestamp } from '@/utils/time'
  import { ACTION_LABEL, ACTION_ORDER, APPOINT_RESULT_NAME, LIST_DEFAULT_STATUSES, VISIT_RESULT_NAME } from '../constants'
  import OrderSearch from './order-search.vue'
  import OrderStatusTag from './order-status-tag.vue'
  import OrderDetailDialog from './order-detail-dialog.vue'
  import RecordDialog from './record-dialog.vue'
  import DispatchDialog from './dispatch-dialog.vue'
  import AppointDialog from './appoint-dialog.vue'
  import VisitDialog from './visit-dialog.vue'
  import HandleDialog from './handle-dialog.vue'
  import EditDialog from './edit-dialog.vue'

  const props = defineProps<{ statuses?: number[]; lockStatus?: boolean; deleted?: boolean }>()
  const deleted = computed(() => !!props.deleted)
  const emit = defineEmits<{
    record: []
    detail: [row: OrderListItem]
    action: [code: string, row: OrderListItem]
  }>()

  const searchForm = ref({
    orderNo: undefined as string | undefined,
    statuses: props.deleted ? [] : props.statuses ? [...props.statuses] : [...LIST_DEFAULT_STATUSES],
    keyword: undefined as string | undefined,
    area: undefined as number | undefined,
    businessType: undefined as string | undefined,
    scheduleRange: [] as string[],
    visitRange: [] as string[]
  })

  const detailVisible = ref(false)
  const detailOrderId = ref('')
  const activeDetail = ref<OrderDetail | null>(null)

  const recordVisible = ref(false)
  const dispatchVisible = ref(false)
  const dispatchMode = ref<'dispatch' | 'reassign'>('dispatch')
  const appointVisible = ref(false)
  const visitVisible = ref(false)
  const visitMode = ref<'visit' | 'update'>('visit')
  const handleVisible = ref(false)
  const editVisible = ref(false)
  const canRecord = ref(false)
  const canExport = ref(false)
  const exporting = ref(false)

  const route = useRoute()

  function openDetailFromQuery() {
    const orderIdFromQuery = route.query.orderId as string
    if (orderIdFromQuery) {
      detailOrderId.value = orderIdFromQuery
      detailVisible.value = true
    }
  }

  watch(() => route.query.orderId, openDetailFromQuery, { immediate: true })

  onMounted(async () => {
    try {
      const res = await fetchMyPerm()
      canRecord.value = !!res?.perms?.record
      canExport.value = !!res?.perms?.export
    } catch {
      canRecord.value = false
      canExport.value = false
    }
  })

  function buildParams() {
    const s = searchForm.value
    return {
      deleted: props.deleted ? '1' : undefined,
      orderNo: s.orderNo,
      statuses: (s.statuses || []).join(','),
      keyword: s.keyword,
      area: s.area,
      businessType: s.businessType,
      scheduleDateStart: s.scheduleRange?.[0],
      scheduleDateEnd: s.scheduleRange?.[1],
      visitDateStart: s.visitRange?.[0],
      visitDateEnd: s.visitRange?.[1]
    }
  }

  // 操作按钮列渲染
  function openRecordNew() {
    activeDetail.value = null
    recordVisible.value = true
  }

  function onOpenDetail(row: OrderListItem) {
    detailOrderId.value = row.id
    activeDetail.value = null
    detailVisible.value = true
  }

  async function handleDetailAction(code: string, row: OrderListItem) {
    detailVisible.value = false
    await handleAction(code, row)
  }

  async function openWithDetail(code: string, row: OrderListItem) {
    activeDetail.value = await fetchOrderDetail(row.id)
    switch (code) {
      case 'recordUpdate':
        recordVisible.value = true
        break
      case 'dispatch':
      case 'reassign':
        dispatchMode.value = code === 'reassign' ? 'reassign' : 'dispatch'
        dispatchVisible.value = true
        break
      case 'appoint':
        appointVisible.value = true
        break
      case 'visit':
      case 'visitUpdate':
        visitMode.value = code === 'visitUpdate' ? 'update' : 'visit'
        visitVisible.value = true
        break
      case 'handle':
        handleVisible.value = true
        break
      case 'adminEdit':
        editVisible.value = true
        break
    }
  }

  async function handleAction(code: string, row: OrderListItem) {
    if (code === 'reopen') {
      await ElMessageBox.confirm('确认将订单重新激活并派单？', '提示', { type: 'warning' })
      await reopenOrder({ id: row.id })
      ElMessage.success('已激活')
      refreshData()
      return
    }
    if (code === 'archiveChange') {
      const toStatus = row.orderStatus === 50 ? 60 : 50
      const text = toStatus === 60 ? '确认将该单转为未成交？' : '确认将该单转为待跟进？'
      await ElMessageBox.confirm(text, '提示', { type: 'warning' })
      await changeOrderArchive({ id: row.id, toStatus })
      ElMessage.success('已更新')
      refreshData()
      return
    }
    if (code === 'delete') {
      await ElMessageBox.confirm(`确认删除客户 ${row.customerName}（${row.contactPhone}）这条订单？`, '提示', {
        type: 'warning'
      })
      await deleteOrder({ id: row.id })
      ElMessage.success('已删除')
      refreshData()
      return
    }
    await openWithDetail(code, row)
  }

  const OperationButtons = defineComponent({
    props: { row: { type: Object, required: true }, onDetail: { type: Function, required: true }, onAction: { type: Function, required: true } },
    setup(p) {
      return () => {
        const row = p.row as OrderListItem
        const buttons: any[] = [h(ElButton, { link: true, type: 'primary', onClick: () => p.onDetail() }, () => '查看')]
        const actions = (row.actions || [])
          .filter((a) => a.enabled)
          .sort((a, b) => ACTION_ORDER.indexOf(a.code) - ACTION_ORDER.indexOf(b.code))
        const shown = actions.slice(0, 2)
        for (const a of shown) {
          buttons.push(
            h(ElButton, { link: true, type: a.code === 'delete' ? 'danger' : 'primary', onClick: () => p.onAction(a.code) }, () => a.label || ACTION_LABEL[a.code] || a.code)
          )
        }
        const rest = actions.slice(2)
        if (rest.length) {
          buttons.push(
            h(ElDropdown, { trigger: 'click', onCommand: (code: string) => p.onAction(code) }, {
              default: () => h(ElButton, { link: true, type: 'primary' }, () => `更多 ${'\u25BC'}`),
              dropdown: () => h(ElDropdownMenu, {}, () => rest.map((a) => h(ElDropdownItem, { command: a.code }, () => a.label || ACTION_LABEL[a.code] || a.code)))
            })
          )
        }
        return h('div', { class: 'flex items-center gap-1' }, buttons)
      }
    }
  })


  const {
    columns,
    columnChecks,
    data,
    loading,
    pagination,
    searchParams,
    resetSearchParams,
    handleSizeChange,
    handleCurrentChange,
    refreshData,
    getData
  } = useTable({
    core: {
      apiFn: fetchOrderList,
      apiParams: {
        page: 1,
        pageSize: 20,
        ...buildParams()
      },
      paginationKey: { current: 'page', size: 'pageSize' },
      columnsFactory: () => [
        {
          prop: 'orderNo',
          label: '订单编号',
          width: 150
        },
        {
          prop: 'customerName',
          label: '客户',
          width: 100
        },
        {
          prop: 'contactPhone',
          label: '联系电话',
          width: 130
        },
        {
          prop: 'areaLabel',
          label: '区域',
          width: 90,
          formatter: (row: OrderListItem) => row.areaLabel || '-'
        },
        {
          prop: 'businessType',
          label: '预约业务',
          minWidth: 110,
          showOverflowTooltip: true,
          formatter: (row: OrderListItem) => row.businessType || '-'
        },
        {
          prop: 'orderStatus',
          label: '状态',
          width: 110,
          formatter: (row: OrderListItem) => h(OrderStatusTag, { status: row.orderStatus })
        },
        {
          prop: 'handlerName',
          label: '当前责任人',
          width: 110,
          formatter: (row: OrderListItem) => row.handlerName || '-'
        },
        {
          prop: 'appointResult',
          label: '预约结果',
          width: 90,
          formatter: (row: OrderListItem) => APPOINT_RESULT_NAME[row.appointResult] || '-'
        },
        {
          prop: 'visitResult',
          label: '上门结果',
          width: 90,
          formatter: (row: OrderListItem) => VISIT_RESULT_NAME[row.visitResult] || '-'
        },
        {
          prop: 'updatedAt',
          label: '更新时间',
          width: 170,
          formatter: (row: OrderListItem) => formatTimestamp(row.updatedAt)
        },
        {
          prop: 'operation',
          label: '操作',
          width: 240,
          fixed: 'right',
          formatter: (row: OrderListItem) => h(OperationButtons, { row, onDetail: () => onOpenDetail(row), onAction: (code: string) => handleAction(code, row) })
        }
      ]
    }
  })

  function currentParams() {
    return { ...searchParams, ...buildParams() }
  }

  function handleSearch() {
    Object.assign(searchParams, buildParams())
    getData()
  }

  function handleReset() {
    searchForm.value = {
      orderNo: undefined,
      statuses: props.deleted ? [] : props.statuses ? [...props.statuses] : [...LIST_DEFAULT_STATUSES],
      keyword: undefined,
      area: undefined,
      businessType: undefined,
      scheduleRange: [],
      visitRange: []
    }
    resetSearchParams()
  }

  async function handleExport() {
    if (exporting.value) return
    exporting.value = true
    try {
      const blob = await exportOrders(currentParams())
      const url = URL.createObjectURL(blob)
      const link = document.createElement('a')
      link.href = url
      link.download = `订单导出-${Date.now()}.xlsx`
      link.click()
      URL.revokeObjectURL(url)
    } catch {
      ElMessage.error('导出失败')
    } finally {
      exporting.value = false
    }
  }

  defineExpose({ refreshData })
</script>