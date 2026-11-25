<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 订单导出模板管理 -->
<template>
  <div class="art-full-height">
    <ElCard shadow="never">
      <div class="toolbar">
        <ElButton type="primary" @click="openUpload">上传模板</ElButton>
        <ElButton @click="handleDownload(undefined)">下载内置模板</ElButton>
        <ElButton :loading="loading" @click="load">刷新</ElButton>
      </div>
      <ElTable :data="list" border size="small" v-loading="loading">
        <ElTableColumn prop="name" label="模板名称" min-width="160" />
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="row.isEnabled === 1 ? 'success' : 'info'">{{ row.isEnabled === 1 ? '启用中' : '未启用' }}</ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn label="更新时间" width="180">
          <template #default="{ row }">{{ formatTimestamp(row.updatedAt) }}</template>
        </ElTableColumn>
        <ElTableColumn label="操作" width="260" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" @click="handleDownload(row.id)">下载</ElButton>
            <ElButton link type="primary" :disabled="row.isEnabled === 1" @click="handleEnable(row)">启用</ElButton>
            <ElButton link type="danger" :disabled="row.isEnabled === 1" @click="handleDelete(row)">删除</ElButton>
          </template>
        </ElTableColumn>
      </ElTable>
    </ElCard>

    <ElDialog v-model="uploadVisible" title="上传导出模板" width="560">
      <ElForm label-width="90px">
        <ElFormItem label="模板名称">
          <ElInput v-model="uploadName" maxlength="100" />
        </ElFormItem>
        <ElFormItem label="模板文件">
          <ElUpload :auto-upload="false" :limit="1" accept=".xlsx" :on-change="onFileChange" :file-list="fileList" />
        </ElFormItem>
      </ElForm>
      <ElAlert v-if="mapping" type="success" :closable="false" class="mt-2">
        已识别 {{ Object.keys(mapping).length }} 个表头：{{ Object.keys(mapping).join('、') }}
      </ElAlert>
      <template #footer>
        <ElButton @click="uploadVisible = false">取消</ElButton>
        <ElButton type="primary" :loading="uploading" @click="handleUpload">上传</ElButton>
      </template>
    </ElDialog>
  </div>
</template>

<script setup lang="ts">
  import { ElMessage, ElMessageBox } from 'element-plus'
  import { formatTimestamp } from '@/utils/time'
  import { uploadFileApi } from '@/api/backend/common/upload'
  import { deleteTemplate, downloadTemplate, enableTemplate, fetchTemplateList, uploadTemplate } from '@/api/order/config'
  import type { ExportTemplate } from '@/api/order/types'

  defineOptions({ name: 'OrderTemplateConfig' })

  const list = ref<ExportTemplate[]>([])
  const loading = ref(false)
  const uploadVisible = ref(false)
  const uploading = ref(false)
  const uploadName = ref('')
  const mapping = ref<Record<string, string> | null>(null)
  const file = ref<File | null>(null)
  const fileList = ref<any[]>([])

  async function load() {
    loading.value = true
    try {
      const res = await fetchTemplateList()
      list.value = res?.list || []
    } finally {
      loading.value = false
    }
  }

  function openUpload() {
    uploadName.value = ''
    mapping.value = null
    file.value = null
    fileList.value = []
    uploadVisible.value = true
  }

  function onFileChange(f: any) {
    file.value = f.raw
    fileList.value = [f]
  }

  async function handleUpload() {
    if (!file.value) {
      ElMessage.warning('请选择模板文件')
      return
    }
    uploading.value = true
    try {
      const up: any = await uploadFileApi(file.value)
      const attachmentId = up?.id || up?.attachmentId
      const res: any = await uploadTemplate({ attachmentId: String(attachmentId), name: uploadName.value || '订单导出模板' })
      mapping.value = res?.columnMap ? JSON.parse(res.columnMap) : {}
      ElMessage.success('模板已上传，可在列表中启用')
      await load()
    } catch (e: any) {
      ElMessage.error(e?.message || '上传失败')
    } finally {
      uploading.value = false
    }
  }

  async function handleEnable(row: ExportTemplate) {
    await ElMessageBox.confirm('启用后导出立即使用该模板，确认？', '提示', { type: 'warning' })
    await enableTemplate(row.id)
    ElMessage.success('已启用')
    await load()
  }

  async function handleDelete(row: ExportTemplate) {
    await ElMessageBox.confirm('确认删除该模板？', '提示', { type: 'warning' })
    await deleteTemplate(row.id)
    ElMessage.success('已删除')
    await load()
  }

  async function handleDownload(id?: string) {
    const blob = await downloadTemplate(id)
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = '订单导出模板.xlsx'
    link.click()
    URL.revokeObjectURL(url)
  }

  onMounted(load)
</script>

<style lang="scss" scoped>
  .toolbar { display: flex; gap: 8px; margin-bottom: 12px; }
</style>
