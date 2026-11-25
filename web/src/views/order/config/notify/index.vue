<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单通知规则 -->
<template>
  <div class="art-full-height">
    <ElCard shadow="never">
      <ElTable :data="list" border size="small" v-loading="loading">
        <ElTableColumn prop="actionName" label="动作" width="140" />
        <ElTableColumn label="开关" width="90" align="center">
          <template #default="{ row }">
            <ElSwitch v-model="row.enabled" :active-value="1" :inactive-value="0" @change="handleToggle(row)" />
          </template>
        </ElTableColumn>
        <ElTableColumn label="通知对象" min-width="220">
          <template #default="{ row }">{{ receiverText(row) }}</template>
        </ElTableColumn>
        <ElTableColumn prop="titleTemplate" label="标题" min-width="180" />
        <ElTableColumn label="操作" width="100">
          <template #default="{ row }">
            <ElButton link type="primary" @click="openEdit(row)">编辑</ElButton>
          </template>
        </ElTableColumn>
      </ElTable>
    </ElCard>

    <ElDialog v-model="editVisible" title="编辑通知规则" width="640">
      <ElForm label-width="100px">
        <ElFormItem label="动作">
          <ElInput :model-value="form.actionName" disabled />
        </ElFormItem>
        <ElFormItem label="启用">
          <ElSwitch v-model="form.enabled" :active-value="1" :inactive-value="0" />
        </ElFormItem>
        <ElFormItem label="通知角色">
          <ElSelect v-model="form.roles" multiple collapse-tags style="width: 100%" placeholder="按角色通知">
            <ElOption v-for="role in roleOptions" :key="role.key" :label="role.name" :value="role.key" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="固定对象">
          <ElCheckboxGroup v-model="form.vars">
            <ElCheckbox label="creator">录单人</ElCheckbox>
            <ElCheckbox label="agent">当前收单员</ElCheckbox>
            <ElCheckbox label="dispatcher">派单员</ElCheckbox>
            <ElCheckbox label="handler">当前责任人</ElCheckbox>
          </ElCheckboxGroup>
        </ElFormItem>
        <ElFormItem label="用户ID">
          <ElInput v-model="form.userIds" placeholder="多个用逗号分隔" />
        </ElFormItem>
        <ElFormItem label="标题">
          <ElInput v-model="form.titleTemplate" maxlength="255" />
        </ElFormItem>
        <ElFormItem label="内容">
          <ElInput v-model="form.contentTemplate" type="textarea" :rows="2" maxlength="500" />
        </ElFormItem>
        <ElFormItem label="变量提示">
          <span class="hint">{orderNo} {customerName} {statusName} {operator} {reason}</span>
        </ElFormItem>
      </ElForm>
      <template #footer>
        <ElButton @click="editVisible = false">取消</ElButton>
        <ElButton type="primary" :loading="saving" @click="handleSave">保存</ElButton>
      </template>
    </ElDialog>
  </div>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { fetchNotifyRules, saveNotifyRule } from '@/api/order/config'
  import type { NotifyRule } from '@/api/order/types'

  defineOptions({ name: 'OrderNotifyConfig' })

  const list = ref<NotifyRule[]>([])
  const loading = ref(false)
  const editVisible = ref(false)
  const saving = ref(false)
  const roleOptions = [
    { key: 'telemarketer', name: '话务员' },
    { key: 'dispatcher', name: '派单员' },
    { key: 'agent', name: '收单员' }
  ]
  const form = reactive({
    id: '',
    action: '',
    actionName: '',
    enabled: 1,
    roles: [] as string[],
    vars: [] as string[],
    userIds: '',
    titleTemplate: '',
    contentTemplate: ''
  })

  async function load() {
    loading.value = true
    try {
      const res = await fetchNotifyRules()
      list.value = res?.list || []
    } finally {
      loading.value = false
    }
  }

  function parseReceiver(row: NotifyRule) {
    try {
      const arr = JSON.parse(row.receiverJson || '[]') as { type: string; value: string }[]
      return arr
    } catch {
      return []
    }
  }

  function receiverText(row: NotifyRule) {
    const arr = parseReceiver(row)
    if (!arr.length) return '未配置'
    const names: Record<string, string> = {
      creator: '录单人',
      agent: '当前收单员',
      dispatcher: '派单员',
      handler: '当前责任人'
    }
    return arr
      .map((r) => {
        if (r.type === 'role') return roleOptions.find((o) => o.key === r.value)?.name || r.value
        if (r.type === 'user') return `用户${r.value}`
        return names[r.type] || r.type
      })
      .join('、')
  }

  function openEdit(row: NotifyRule) {
    const arr = parseReceiver(row)
    form.id = row.id
    form.action = row.action
    form.actionName = row.actionName
    form.enabled = row.enabled
    form.roles = arr.filter((r) => r.type === 'role').map((r) => r.value)
    form.vars = arr.filter((r) => ['creator', 'agent', 'dispatcher', 'handler'].includes(r.type)).map((r) => r.type)
    form.userIds = arr.filter((r) => r.type === 'user').map((r) => r.value).join(',')
    form.titleTemplate = row.titleTemplate
    form.contentTemplate = row.contentTemplate
    editVisible.value = true
  }

  function buildReceiver() {
    const arr: { type: string; value: string }[] = []
    for (const role of form.roles) arr.push({ type: 'role', value: role })
    for (const v of form.vars) arr.push({ type: v, value: '' })
    for (const id of form.userIds.split(',').map((s) => s.trim()).filter(Boolean)) arr.push({ type: 'user', value: id })
    return JSON.stringify(arr)
  }

  async function handleSave() {
    if (saving.value) return
    saving.value = true
    try {
      await saveNotifyRule({
        id: form.id,
        action: form.action,
        enabled: form.enabled,
        receiverJson: buildReceiver(),
        titleTemplate: form.titleTemplate,
        contentTemplate: form.contentTemplate
      })
      ElMessage.success('已保存')
      editVisible.value = false
      await load()
    } finally {
      saving.value = false
    }
  }

  async function handleToggle(row: NotifyRule) {
    await saveNotifyRule({
      id: row.id,
      action: row.action,
      enabled: row.enabled,
      receiverJson: row.receiverJson,
      titleTemplate: row.titleTemplate,
      contentTemplate: row.contentTemplate
    })
    ElMessage.success(row.enabled ? '已启用' : '已停用')
  }

  onMounted(load)
</script>

<style lang="scss" scoped>
  .hint { color: var(--el-text-color-secondary); font-size: 12px; }
</style>
