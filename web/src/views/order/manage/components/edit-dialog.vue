<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 修改弹窗，全字段与状态 -->
<template>
  <ElDialog v-model="visible" title="修改订单" width="900" top="5vh" destroy-on-close>
    <ElAlert type="warning" :closable="false" show-icon title="直接修改全部字段与状态，操作会全部留痕" class="mb-3" />
    <ElForm label-width="90px">
      <ElRow :gutter="12">
        <ElCol :span="8">
          <ElFormItem label="订单状态">
            <ElSelect v-model="form.orderStatus" style="width: 100%">
              <ElOption v-for="(name, key) in ORDER_STATUS_NAME" :key="key" :label="name" :value="Number(key)" />
            </ElSelect>
          </ElFormItem>
        </ElCol>
        <ElCol :span="8">
          <ElFormItem label="录单话务员">
            <ElInputNumber v-model="form.telemarketerId" :min="0" controls-position="right" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="8">
          <ElFormItem label="当前收单员">
            <ElInputNumber v-model="form.agentId" :min="0" controls-position="right" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="8">
          <ElFormItem label="客户姓名">
            <ElInput v-model="form.customerName" maxlength="20" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="8">
          <ElFormItem label="联系电话">
            <ElInput v-model="form.contactPhone" maxlength="50" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="8">
          <ElFormItem label="排单日期">
            <ElDatePicker v-model="form.scheduleDate" type="date" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="24">
          <ElFormItem label="安装地址">
            <ElInput v-model="form.installAddress" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="预约结果">
            <ElSelect v-model="form.appointResult" style="width: 100%">
              <ElOption label="成功" :value="1" />
              <ElOption label="失败" :value="2" />
            </ElSelect>
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="预约上门时间">
            <ElDatePicker v-model="form.appointTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="24">
          <ElFormItem label="预约情况">
            <ElInput v-model="form.appointDesc" type="textarea" :rows="2" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="上门结果">
            <ElSelect v-model="form.visitResult" style="width: 100%">
              <ElOption label="成交" :value="1" />
              <ElOption label="未成交" :value="2" />
            </ElSelect>
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="上门日期">
            <ElDatePicker v-model="form.visitDate" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="24">
          <ElFormItem label="未成交原因">
            <ElInput v-model="form.visitFailReason" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="成交业务">
            <ElInput v-model="form.dealtBusinessType" maxlength="100" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="宽带账号">
            <ElInput v-model="form.broadbandAccount" maxlength="50" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="未成交或跟进原因">
            <ElInput v-model="form.archiveReason" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="处理备注">
            <ElInput v-model="form.archiveRemark" maxlength="255" />
          </ElFormItem>
        </ElCol>
      </ElRow>
    </ElForm>
    <template #footer>
      <ElButton @click="visible = false">取消</ElButton>
      <ElButton type="primary" :loading="saving" @click="handleSubmit">保存</ElButton>
    </template>
  </ElDialog>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { adminSaveOrder } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'
  import { ORDER_STATUS_NAME } from '../constants'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null }>()
  const emit = defineEmits<{ submitted: [] }>()

  const saving = ref(false)
  const form = reactive<Record<string, any>>({})

  function init() {
    const o = props.order as any
    Object.assign(form, {
      orderStatus: o?.orderStatus ?? 10,
      telemarketerId: o?.telemarketerId ?? 0,
      agentId: o?.agentId ?? 0,
      customerName: o?.customerName || '',
      contactPhone: o?.contactPhone || '',
      scheduleDate: o?.scheduleDate || undefined,
      installAddress: o?.installAddress || '',
      appointResult: o?.appointResult || undefined,
      appointTime: o?.appointTime || undefined,
      appointDesc: o?.appointDesc || '',
      visitResult: o?.visitResult || undefined,
      visitDate: o?.visitDate || undefined,
      visitFailReason: o?.visitFailReason || '',
      dealtBusinessType: o?.dealtBusinessType || '',
      broadbandAccount: o?.broadbandAccount || '',
      archiveReason: o?.archiveReason || '',
      archiveRemark: o?.archiveRemark || ''
    })
  }

  async function handleSubmit() {
    if (saving.value) return
    saving.value = true
    try {
      await adminSaveOrder({ id: props.order?.id, ...form })
      ElMessage.success('已保存')
      visible.value = false
      emit('submitted')
    } finally {
      saving.value = false
    }
  }

  watch(
    () => visible.value,
    (v) => {
      if (v) init()
    }
  )
</script>
