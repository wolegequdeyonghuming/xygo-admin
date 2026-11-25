<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单状态标签 -->
<template>
  <ElTag :type="tagType" size="small" effect="light">{{ text }}</ElTag>
</template>

<script setup lang="ts">
  import { ORDER_STATUS_NAME, ORDER_STATUS_TAG } from '../constants'

  const props = defineProps<{ status: number }>()

  const text = computed(() => ORDER_STATUS_NAME[props.status] || '未知')
  const tagType = computed(() => ORDER_STATUS_TAG[props.status] || 'info')
</script>
