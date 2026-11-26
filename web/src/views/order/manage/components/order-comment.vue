<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单详细情况 -->
<template>
  <div class="order-comment">
    <div class="comment-header">
      <span class="title">详细情况</span>
      <ElButton link type="primary" @click="dialogVisible = true">全部详细情况 ({{ list.length }})</ElButton>
    </div>
    <div v-if="latest" class="latest">
      <div class="latest-meta">{{ latest.userName }} · {{ formatTimestamp(latest.createdAt) }}</div>
      <div class="latest-content">{{ latest.content }}</div>
    </div>
    <ElEmpty v-else description="暂无详细情况" :image-size="60" />
    <div class="comment-input">
      <ElInput
        v-model="content"
        type="textarea"
        :rows="2"
        maxlength="500"
        show-word-limit
        placeholder="填写详细情况"
        @keyup.ctrl.enter="handleAdd"
      />
      <ElButton type="primary" :loading="saving" @click="handleAdd">发表</ElButton>
    </div>

    <ElDialog v-model="dialogVisible" title="全部详细情况" width="640">
      <div class="dialog-list">
        <div v-for="item in list" :key="item.id" class="dialog-item">
          <div class="dialog-meta">
            <span>{{ item.userName }} · {{ formatTimestamp(item.createdAt) }}</span>
            <ElButton v-if="canDeleteComment && item.userId === currentUserId" link type="danger" @click="handleDelete(item)">删除</ElButton>
          </div>
          <div class="dialog-content">{{ item.content }}</div>
        </div>
        <ElEmpty v-if="!list.length" description="暂无详细情况" :image-size="60" />
      </div>
    </ElDialog>
  </div>
</template>

<script setup lang="ts">
  import { ElMessage, ElMessageBox } from 'element-plus'
  import { formatTimestamp } from '@/utils/time'
  import { addOrderComment, deleteOrderComment, fetchOrderComments } from '@/api/order/manage'
  import type { OrderCommentItem } from '@/api/order/types'
  import { useUserStore } from '@/store/modules/user'
  import { fetchMyPerm } from '@/api/order/manage'

  const props = defineProps<{ orderId: string }>()
  const userStore = useUserStore()
  const currentUserId = computed(() => Number((userStore.info as any)?.userId || 0))
  const canDeleteComment = ref(false)

  onMounted(async () => {
    try {
      const res = await fetchMyPerm()
      canDeleteComment.value = !!res?.perms?.commentDelete
    } catch {
      canDeleteComment.value = false
    }
  })

  const list = ref<OrderCommentItem[]>([])
  const content = ref('')
  const saving = ref(false)
  const dialogVisible = ref(false)

  const latest = computed(() => list.value[list.value.length - 1])

  async function load() {
    if (!props.orderId) return
    const res = await fetchOrderComments(props.orderId)
    list.value = res?.list || []
  }

  async function handleAdd() {
    const text = content.value.trim()
    if (!text || saving.value) return
    saving.value = true
    try {
      await addOrderComment({ orderId: props.orderId, content: text })
      content.value = ''
      await load()
    } finally {
      saving.value = false
    }
  }

  async function handleDelete(item: OrderCommentItem) {
    await ElMessageBox.confirm('确认删除这条详细情况？', '提示', { type: 'warning' })
    await deleteOrderComment(item.id)
    ElMessage.success('已删除')
    await load()
  }

  watch(
    () => props.orderId,
    () => load(),
    { immediate: true }
  )
</script>

<style lang="scss" scoped>
  .order-comment {
    margin-top: 16px;
    border-top: 1px solid var(--el-border-color-lighter);
    padding-top: 12px;
  }
  .comment-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    .title { font-weight: 600; }
  }
  .latest {
    margin: 8px 0;
    padding: 8px 10px;
    background: var(--el-fill-color-lighter);
    border-radius: 6px;
  }
  .latest-meta { font-size: 12px; color: var(--el-text-color-secondary); }
  .latest-content { margin-top: 4px; font-size: 13px; white-space: pre-wrap; }
  .comment-input { display: flex; gap: 8px; align-items: flex-end; }
  .dialog-list { max-height: 50vh; overflow-y: auto; }
  .dialog-item { padding: 8px 0; border-bottom: 1px dashed var(--el-border-color-lighter); }
  .dialog-meta { display: flex; justify-content: space-between; font-size: 12px; color: var(--el-text-color-secondary); }
  .dialog-content { margin-top: 4px; font-size: 13px; white-space: pre-wrap; }
</style>