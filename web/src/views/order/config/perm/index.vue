<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单权限配置 -->
<template>
  <div class="art-full-height">
    <ElCard shadow="never">
      <ElTabs v-model="activeTab">
        <ElTabPane label="数据权限" name="scope">
          <ElTable :data="config.roles" border size="small">
            <ElTableColumn prop="name" label="角色" width="160" />
            <ElTableColumn label="可见范围" width="220">
              <template #default="{ row }">
                <ElSelect v-model="scopeMap[row.key]" :disabled="!isAdmin" style="width: 100%">
                  <ElOption label="全部订单" value="all" />
                  <ElOption label="本人录的单" value="own_record" />
                  <ElOption label="派给本人的单" value="own_agent" />
                  <ElOption label="本人相关" value="own_related" />
                </ElSelect>
              </template>
            </ElTableColumn>
            <ElTableColumn label="状态过滤">
              <template #default="{ row }">
                <ElSelect v-model="statusMap[row.key]" :disabled="!isAdmin" multiple collapse-tags placeholder="不限" style="width: 100%">
                  <ElOption v-for="(name, key) in ORDER_STATUS_NAME" :key="key" :label="name" :value="Number(key)" />
                </ElSelect>
              </template>
            </ElTableColumn>
          </ElTable>
        </ElTabPane>

        <ElTabPane label="步骤操作" name="step">
          <ElTable :data="config.roles" border size="small">
            <ElTableColumn prop="name" label="角色" width="160" />
            <ElTableColumn v-for="item in STEP_PERMS" :key="item.key" :label="item.label" width="120" align="center">
              <template #default="{ row }">
                <ElCheckbox v-model="permMap[row.key][item.key]" :disabled="!isAdmin" :true-value="1" :false-value="0" />
              </template>
            </ElTableColumn>
          </ElTable>
        </ElTabPane>

        <ElTabPane label="按钮权限" name="button">
          <ElTable :data="config.roles" border size="small">
            <ElTableColumn prop="name" label="角色" width="160" />
            <ElTableColumn v-for="item in BUTTON_PERMS" :key="item.key" :label="item.label" width="120" align="center">
              <template #default="{ row }">
                <ElCheckbox v-model="permMap[row.key][item.key]" :true-value="1" :false-value="0" />
              </template>
            </ElTableColumn>
          </ElTable>
        </ElTabPane>
      </ElTabs>

      <div class="footer">
        <ElButton v-if="isAdmin" type="primary" :loading="saving" @click="handleSave">保存配置</ElButton>
        <ElButton :loading="loading" @click="load">重新读取</ElButton>
      </div>
    </ElCard>
  </div>
</template>

<script setup lang="ts">
  import { ElMessage } from 'element-plus'
  import { fetchOrderConfig, saveScopeBatch, savePermConfig } from '@/api/order/config'
  import { fetchMyPerm } from '@/api/order/manage'
  import { ORDER_STATUS_NAME } from '../../manage/constants'

  defineOptions({ name: 'OrderPermConfig' })

  const STEP_PERMS = [
    { key: 'record', label: '录单' },
    { key: 'dispatch', label: '派单' },
    { key: 'appoint', label: '预约' },
    { key: 'visit', label: '上门' },
    { key: 'handle', label: '话务处理' }
  ]
  const BUTTON_PERMS = [
    { key: 'reopen', label: '激活' },
    { key: 'archiveChange', label: '状态互转' },
    { key: 'delete', label: '删除' },
    { key: 'export', label: '导出' },
    { key: 'commentAdd', label: '评论' },
    { key: 'commentDelete', label: '删评论' },
    { key: 'adminEdit', label: '修改' }
  ]
  const ALL_PERMS = [...STEP_PERMS, ...BUTTON_PERMS]

  const activeTab = ref('scope')
  const config = reactive<{ roles: any[]; perms: any[]; scopes: any[] }>({ roles: [], perms: [], scopes: [] })
  const scopeMap = reactive<Record<string, string>>({})
  const statusMap = reactive<Record<string, number[]>>({})
  const permMap = reactive<Record<string, Record<string, number>>>({})
  const loading = ref(false)
  const isAdmin = ref(false)
  const saving = ref(false)

  function resetMaps() {
    for (const key of Object.keys(scopeMap)) delete scopeMap[key]
    for (const key of Object.keys(statusMap)) delete statusMap[key]
    for (const key of Object.keys(permMap)) delete permMap[key]
    for (const role of config.roles) {
      scopeMap[role.key] = 'all'
      statusMap[role.key] = []
      permMap[role.key] = {}
      for (const item of ALL_PERMS) permMap[role.key][item.key] = 0
    }
    for (const sc of config.scopes) {
      scopeMap[sc.roleKey] = sc.scopeType
      statusMap[sc.roleKey] = sc.statusFilter ? sc.statusFilter.split(',').map(Number) : []
    }
    for (const pm of config.perms) {
      if (!permMap[pm.roleKey]) continue
      permMap[pm.roleKey][pm.permKey] = pm.canOperate
    }
  }

  async function load() {
    loading.value = true
    try {
      const permRes = await fetchMyPerm()
      isAdmin.value = !!permRes?.perms?.isAdmin
      const res = await fetchOrderConfig()
      config.roles = res?.roles || []
      config.perms = res?.perms || []
      config.scopes = res?.scopes || []
      resetMaps()
    } finally {
      loading.value = false
    }
  }

  async function handleSave() {
    if (saving.value) return
    saving.value = true
    try {
      const scopeItems = config.roles.map((role: any) => ({
        roleKey: role.key,
        scopeType: scopeMap[role.key] || 'all',
        statusFilter: (statusMap[role.key] || []).join(',')
      }))
      await saveScopeBatch(scopeItems)
      const items: { roleKey: string; permKey: string; canOperate: number }[] = []
      for (const role of config.roles) {
        for (const item of ALL_PERMS) {
          items.push({ roleKey: role.key, permKey: item.key, canOperate: permMap[role.key]?.[item.key] || 0 })
        }
      }
      await savePermConfig(items)
      ElMessage.success('已保存')
      await load()
    } finally {
      saving.value = false
    }
  }

  onMounted(load)
</script>

<style lang="scss" scoped>
  .footer {
    display: flex;
    gap: 8px;
    margin-top: 16px;
  }
</style>