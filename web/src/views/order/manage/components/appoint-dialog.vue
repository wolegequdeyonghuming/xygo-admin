<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 预约弹窗 -->
<template>
  <ElDialog v-model="visible" title="预约" width="620" destroy-on-close>
    <ElForm label-width="100px">
      <ElFormItem label="预约结果" required>
        <ElRadioGroup v-model="form.result">
          <ElRadio :value="0">暂存</ElRadio>
          <ElRadio :value="1">成功</ElRadio>
          <ElRadio :value="2">失败</ElRadio>
        </ElRadioGroup>
      </ElFormItem>
      <ElFormItem v-if="form.result === 1" label="预约上门时间" required>
        <ElDatePicker v-model="form.appointTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" style="width: 100%" />
      </ElFormItem>
      <ElFormItem label="预约情况" :required="form.result === 2">
        <ElInput v-model="form.appointDesc" type="textarea" :rows="3" maxlength="255" placeholder="失败时把原因写在这里" />
      </ElFormItem>
    </ElForm>
    <template #footer>
      <ElButton @click="visible = false">取消</ElButton>
      <ElButton type="primary" :loading="saving" @click="handleSubmit">提交</ElButton>
    </template>
  </ElDialog>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { saveOrderAppoint } from '@/api/order/manage'
  import type { OrderDetail } from '@/api/order/types'

  const visible = defineModel<boolean>('visible', { default: false })
  const props = defineProps<{ order?: OrderDetail | null }>()
  const emit = defineEmits<{ submitted: [] }>()

  const saving = ref(false)
  const form = reactive({ result: 0, appointTime: '' as string | undefined, appointDesc: '' })

  function init() {
    form.result = props.order?.appointResult || 0
    form.appointTime = props.order?.appointTime || undefined
    form.appointDesc = props.order?.appointDesc || ''
  }

  async function handleSubmit() {
    if (saving.value) return
    if (form.result === 1 && !form.appointTime) {
      ElMessage.warning('预约成功需要填写预约上门时间')
      return
    }
    if (form.result === 2 && !form.appointDesc.trim()) {
      ElMessage.warning('预约失败需要填写预约情况')
      return
    }
    saving.value = true
    try {
      await saveOrderAppoint({ id: props.order?.id, ...form })
      ElMessage.success('已提交预约')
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
