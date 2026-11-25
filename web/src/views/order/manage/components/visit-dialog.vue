<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 完工弹窗，30 上门与 90 编辑完工共用 -->
<template>
  <ElDialog v-model="visible" :title="isUpdate ? '编辑完工' : '上门'" width="820" destroy-on-close>
    <ElForm label-width="100px">
      <ElFormItem label="上门结果" required>
        <ElRadioGroup v-model="form.result" :disabled="isUpdate">
          <ElRadio :value="0">暂存</ElRadio>
          <ElRadio :value="1">成交</ElRadio>
          <ElRadio :value="2">未成交</ElRadio>
        </ElRadioGroup>
      </ElFormItem>
      <ElRow :gutter="12">
        <ElCol :span="12">
          <ElFormItem label="上门日期">
            <ElDatePicker v-model="form.visitDate" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol v-if="form.result === 2" :span="12">
          <ElFormItem label="未成交原因" required>
            <ElInput v-model="form.visitFailReason" maxlength="255" />
          </ElFormItem>
        </ElCol>
      </ElRow>

      <template v-if="form.result !== 2">
        <ElRow :gutter="12">
          <ElCol :span="12">
            <ElFormItem label="成交业务">
              <ElInput v-model="form.dealtBusinessType" maxlength="100" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="携转情况">
              <ElInput v-model="form.portingStatus" maxlength="255" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="客户实际姓名">
              <ElInput v-model="form.customerRealName" maxlength="20" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="身份证号">
              <ElInput v-model="form.customerIdNumber" maxlength="50" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="实缴额度">
              <ElInputNumber v-model="form.paidAmount" :min="0" :precision="2" controls-position="right" style="width: 100%" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="是否乡下单">
              <ElSwitch v-model="form.isRuralOrder" :active-value="1" :inactive-value="0" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="新开号码">
              <ElInput v-model="form.newPhoneNo" maxlength="50" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="终端串码">
              <ElInput v-model="form.deviceSerial" maxlength="50" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="宽带账号">
              <ElInput v-model="form.broadbandAccount" maxlength="50" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="是否完工">
              <ElSwitch v-model="form.isCompleted" :active-value="1" :inactive-value="0" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="话补">
              <ElInputNumber v-model="form.subsidyAmount" :min="0" :precision="2" controls-position="right" style="width: 100%" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="工号">
              <ElInput v-model="form.agencyNo" maxlength="10" />
            </ElFormItem>
          </ElCol>
          <ElCol :span="12">
            <ElFormItem label="是否纯新增">
              <ElSelect v-model="form.isNew" clearable style="width: 100%">
                <ElOption label="是" value="1" />
                <ElOption label="否" value="0" />
              </ElSelect>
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
  import { saveOrderVisit } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null; mode?: 'visit' | 'update' }>()
  const emit = defineEmits<{ submitted: [] }>()

  const saving = ref(false)
  const isUpdate = computed(() => props.mode === 'update')

  const form = reactive({
    result: 1,
    visitDate: '' as string | undefined,
    visitFailReason: '',
    dealtBusinessType: '',
    portingStatus: '',
    customerRealName: '',
    customerIdNumber: '',
    paidAmount: 0,
    isRuralOrder: 0,
    newPhoneNo: '',
    deviceSerial: '',
    broadbandAccount: '',
    isCompleted: 0,
    subsidyAmount: 0,
    agencyNo: '',
    isNew: ''
  })

  function init() {
    const o = props.order
    form.result = props.mode === 'update' ? o?.visitResult || 1 : 1
    form.visitDate = o?.visitDate || undefined
    form.visitFailReason = o?.visitFailReason || ''
    form.dealtBusinessType = o?.dealtBusinessType || ''
    form.portingStatus = o?.portingStatus || ''
    form.customerRealName = o?.customerRealName || ''
    form.customerIdNumber = o?.customerIdNumber || ''
    form.paidAmount = o?.paidAmount || 0
    form.isRuralOrder = o?.isRuralOrder || 0
    form.newPhoneNo = o?.newPhoneNo || ''
    form.deviceSerial = o?.deviceSerial || ''
    form.broadbandAccount = o?.broadbandAccount || ''
    form.isCompleted = o?.isCompleted || 0
    form.subsidyAmount = o?.subsidyAmount || 0
    form.agencyNo = o?.agencyNo || ''
    form.isNew = o?.isNew || ''
  }

  async function handleSubmit() {
    if (saving.value) return
    if (form.result === 2 && !form.visitFailReason.trim()) {
      ElMessage.warning('未成交需要填写原因')
      return
    }
    saving.value = true
    try {
      await saveOrderVisit({ id: props.order?.id, ...form })
      ElMessage.success(isUpdate.value ? '已保存' : '已提交')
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
