<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 录单弹窗 -->
<template>
  <ElDialog v-model="visible" :title="isEdit ? '修改资料' : '录单'" width="720" destroy-on-close>
    <ElForm ref="formRef" :model="form" :rules="rules" label-width="90px">
      <ElRow :gutter="12">
        <ElCol :span="12">
          <ElFormItem label="排单日期" prop="scheduleDate">
            <ElDatePicker v-model="form.scheduleDate" type="date" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="客户姓名" prop="customerName">
            <ElInput v-model="form.customerName" maxlength="20" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="可联系时间">
            <ElInput v-model="form.availableTimeDesc" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="区域">
            <ElSelect v-model="form.area" clearable style="width: 100%">
              <ElOption v-for="item in areaOptions" :key="item.value" :label="item.label" :value="Number(item.value)" />
            </ElSelect>
          </ElFormItem>
        </ElCol>
        <ElCol :span="24">
          <ElFormItem label="安装地址">
            <ElInput v-model="form.installAddress" maxlength="255" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="联系电话" prop="contactPhone">
            <ElInput v-model="form.contactPhone" maxlength="50" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="预约业务">
            <ElInput v-model="form.businessType" maxlength="100" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="到期时间">
            <ElInput v-model="form.expiryDate" maxlength="50" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="12">
          <ElFormItem label="主卡号码">
            <ElInput v-model="form.primaryTelNo" maxlength="50" />
          </ElFormItem>
        </ElCol>
        <ElCol :span="24">
          <ElFormItem label="备注">
            <ElInput v-model="form.remark" type="textarea" :rows="2" maxlength="255" />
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
  import type { FormInstance, FormRules } from 'element-plus'
  import { saveOrderRecord } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'
  import { useDictStore } from '@/store/modules/dict'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null }>()
  const emit = defineEmits<{ submitted: [] }>()

  const dictStore = useDictStore()
  const areaOptions = ref<any[]>([])
  const saving = ref(false)
  const formRef = ref<FormInstance>()
  const isEdit = computed(() => !!props.order?.id)

  const form = reactive({
    scheduleDate: '' as string | undefined,
    customerName: '',
    availableTimeDesc: '',
    area: undefined as number | undefined,
    installAddress: '',
    contactPhone: '',
    businessType: '',
    expiryDate: '',
    primaryTelNo: '',
    remark: ''
  })

  const rules: FormRules = {
    customerName: [{ required: true, message: '客户姓名不能为空', trigger: 'blur' }],
    contactPhone: [{ required: true, message: '联系电话不能为空', trigger: 'blur' }]
  }

  async function init() {
    await dictStore.fetchDictData('area')
    areaOptions.value = dictStore.getDictData('area') as any
    const o = props.order
    form.scheduleDate = o?.scheduleDate || undefined
    form.customerName = o?.customerName || ''
    form.availableTimeDesc = o?.availableTimeDesc || ''
    form.area = o?.area || undefined
    form.installAddress = o?.installAddress || ''
    form.contactPhone = o?.contactPhone || ''
    form.businessType = o?.businessType || ''
    form.expiryDate = o?.expiryDate || ''
    form.primaryTelNo = o?.primaryTelNo || ''
    form.remark = o?.remark || ''
  }

  async function handleSubmit() {
    if (saving.value) return
    const ok = await formRef.value?.validate().catch(() => false)
    if (!ok) return
    saving.value = true
    try {
      await saveOrderRecord({ id: props.order?.id || 0, ...form })
      ElMessage.success(isEdit.value ? '已保存' : '已录单')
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
