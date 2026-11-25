<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 话务处理弹窗 -->
<template>
  <ElDialog v-model="visible" title="话务处理" width="720" destroy-on-close>
    <ElForm label-width="100px">
      <ElFormItem label="处理结果" required>
        <ElRadioGroup v-model="form.outcome">
          <ElRadio value="close">未成交</ElRadio>
          <ElRadio value="follow">待跟进</ElRadio>
          <ElRadio value="reschedule">二次排单</ElRadio>
        </ElRadioGroup>
      </ElFormItem>
      <ElFormItem :label="form.outcome === 'close' ? '未成交原因' : '原因'" :required="form.outcome === 'close'">
        <ElInput v-model="form.archiveReason" maxlength="255" />
      </ElFormItem>
      <ElFormItem label="备注">
        <ElInput v-model="form.archiveRemark" type="textarea" :rows="2" maxlength="255" />
      </ElFormItem>

      <template v-if="form.outcome === 'reschedule'">
        <ElDivider content-position="left">修改基础资料</ElDivider>
        <ElRow :gutter="12">
          <ElCol :span="12">
            <ElFormItem label="排单日期">
              <ElDatePicker v-model="form.scheduleDate" type="date" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="客户姓名">
              <ElInput v-model="form.customerName" maxlength="20" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="可联系时间">
              <ElInput v-model="form.availableTimeDesc" maxlength="255" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="联系电话">
              <ElInput v-model="form.contactPhone" maxlength="50" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="24">
            <ElFormItem label="安装地址">
              <ElInput v-model="form.installAddress" maxlength="255" />
            </ElFormItem>
          </ElCol>
        </ElRow>
      </template>
    </ElForm>
    <template #footer>
      <ElButton @click="visible = false">取消</ElButton>
      <ElButton type="primary" :loading="saving" @click="handleSubmit">提交</ElButton>
    </template>
  </ElDialog>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { handleOrder } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null }>()
  const emit = defineEmits<{ submitted: [] }>()

  const saving = ref(false)
  const form = reactive({
    outcome: 'close',
    archiveReason: '',
    archiveRemark: '',
    scheduleDate: '' as string | undefined,
    customerName: '',
    availableTimeDesc: '',
    contactPhone: '',
    installAddress: ''
  })

  function init() {
    const o = props.order
    form.outcome = 'close'
    form.archiveReason = ''
    form.archiveRemark = ''
    form.scheduleDate = o?.scheduleDate || undefined
    form.customerName = o?.customerName || ''
    form.availableTimeDesc = o?.availableTimeDesc || ''
    form.contactPhone = o?.contactPhone || ''
    form.installAddress = o?.installAddress || ''
  }

  async function handleSubmit() {
    if (saving.value) return
    if (form.outcome === 'close' && !form.archiveReason.trim()) {
      ElMessage.warning('转未成交需要填写原因')
      return
    }
    saving.value = true
    try {
      await handleOrder({ id: props.order?.id, ...form })
      ElMessage.success('已提交')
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
