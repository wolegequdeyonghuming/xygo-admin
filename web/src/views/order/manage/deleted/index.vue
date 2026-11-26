<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 已删除订单 -->
<template>
  <div class="deleted-page">
    <OrderListPage deleted :lock-status="true" @detail="onDetail" />
  </div>
</template>

<script setup lang="ts">
  import OrderListPage from '../components/order-list-page.vue'

  defineOptions({ name: 'OrderDeleted' })

  function onDetail() {
    // 详情由列表页内部弹窗处理
  }
</script>

<style lang="scss" scoped>
  .deleted-page {
    padding: 16px;
  }
</style>
