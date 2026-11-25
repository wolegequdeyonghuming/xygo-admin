<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单搜索栏 -->
<template>
  <ElCard shadow="never" class="mb-3">
    <ElForm :model="modelValue" inline class="order-search-form">
      <ElFormItem label="订单状态" v-if="!lockStatus">
        <ElSelect
          :model-value="modelValue.statuses"
          clearable
          multiple
          collapse-tags
          placeholder="全部"
          style="width: 200px"
          @update:model-value="(v: any) => update('statuses', v)"
        >
          <ElOption v-for="([key, name]) in statusOptions" :key="key" :label="name" :value="Number(key)" />
        </ElSelect>
      </ElFormItem>
      <ElFormItem label="订单编号">
        <ElInput
          :model-value="modelValue.orderNo"
          clearable
          placeholder="订单编号"
          style="width: 160px"
          @update:model-value="(v: any) => update('orderNo', v)"
          @keyup.enter="emit('search')"
        />
      </ElFormItem>
      <ElFormItem label="关键词">
        <ElInput
          :model-value="modelValue.keyword"
          clearable
          placeholder="单号 / 客户 / 电话"
          style="width: 180px"
          @update:model-value="(v: any) => update('keyword', v)"
          @keyup.enter="emit('search')"
        />
      </ElFormItem>
      <ElFormItem label="区县">
        <ElSelect
          :model-value="modelValue.area"
          clearable
          placeholder="全部"
          style="width: 140px"
          @update:model-value="(v: any) => update('area', v)"
        >
          <ElOption v-for="item in areaOptions" :key="item.value" :label="item.label" :value="Number(item.value)" />
        </ElSelect>
      </ElFormItem>
      <ElFormItem label="预约业务">
        <ElInput
          :model-value="modelValue.businessType"
          clearable
          style="width: 140px"
          @update:model-value="(v: any) => update('businessType', v)"
        />
      </ElFormItem>
      <ElFormItem label="排单日期">
        <ElDatePicker
          :model-value="modelValue.scheduleRange"
          type="daterange"
          value-format="YYYY-MM-DD"
          range-separator="至"
          start-placeholder="开始"
          end-placeholder="结束"
          style="width: 240px"
          @update:model-value="(v: any) => update('scheduleRange', v)"
        />
      </ElFormItem>
      <ElFormItem label="上门日期">
        <ElDatePicker
          :model-value="modelValue.visitRange"
          type="daterange"
          value-format="YYYY-MM-DD"
          range-separator="至"
          start-placeholder="开始"
          end-placeholder="结束"
          style="width: 240px"
          @update:model-value="(v: any) => update('visitRange', v)"
        />
      </ElFormItem>
      <ElFormItem>
        <ElButton type="primary" @click="emit('search')">查询</ElButton>
        <ElButton @click="emit('reset')">重置</ElButton>
      </ElFormItem>
    </ElForm>
  </ElCard>
</template>

<script setup lang="ts">
  import { LIST_STATUS_ENTRIES } from '../constants'
  import { useDictStore } from '@/store/modules/dict'

  interface SearchModel {
    orderNo?: string
    statuses?: number[]
    keyword?: string
    area?: number
    businessType?: string
    scheduleRange?: string[]
    visitRange?: string[]
  }

  const props = defineProps<{ modelValue: SearchModel; lockStatus?: boolean }>()
  const emit = defineEmits<{ search: []; reset: [] }>()

  const statusOptions = LIST_STATUS_ENTRIES
  const dictStore = useDictStore()
  const areaOptions = ref<{ label: string; value: string | number }[]>([])

  onMounted(async () => {
    try {
      await dictStore.fetchDictData('area')
      areaOptions.value = dictStore.getDictData('area') as any
    } catch {
      areaOptions.value = []
    }
  })

  function update(key: keyof SearchModel, value: any) {
    props.modelValue[key] = value
  }
</script>

<style lang="scss" scoped>
  .order-search-form {
    :deep(.el-form-item) {
      margin-bottom: 10px;
    }
  }
</style>