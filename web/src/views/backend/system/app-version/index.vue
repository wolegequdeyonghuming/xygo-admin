<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- APP 版本管理：上传 APK、设定版本号、下载与设为当前 -->
<template>
  <div class="art-full-height">
    <ElCard shadow="never">
      <div class="toolbar">
        <ElButton type="primary" @click="openCreate">上传新版本</ElButton>
        <ElButton :loading="loading" @click="load">刷新</ElButton>
      </div>

      <ElAlert type="info" :closable="false" class="mb-3">
        <div class="download-line">
          <span>最新安装包下载地址（登录页二维码指向此地址）：</span>
          <code>{{ latestUrl }}</code>
          <ElButton link type="primary" @click="copy(latestUrl)">复制</ElButton>
          <ElButton link type="primary" @click="openUrl(latestUrl)">下载</ElButton>
        </div>
        <div class="text-xs text-g-500 mt-1">
          版本号请填 APK 实际的 versionCode；按 ABI 分包时 Flutter 会在 build 号前加 ABI 前缀（v7a 1000+、arm64 2000+、x86_64 4000+），要和手机上报的版本号一致，客户端才能正确判断更新。
        </div>
      </ElAlert>

      <ElTable :data="list" border size="small" v-loading="loading">
        <ElTableColumn prop="versionName" label="版本名" width="110" />
        <ElTableColumn prop="versionCode" label="版本号" width="110" />
        <ElTableColumn label="当前" width="80">
          <template #default="{ row }">
            <ElTag v-if="row.isCurrent" type="success">当前</ElTag>
            <span v-else>-</span>
          </template>
        </ElTableColumn>
        <ElTableColumn label="强制更新" width="90">
          <template #default="{ row }">
            <ElTag v-if="row.forceUpdate" type="danger">强制</ElTag>
            <span v-else>-</span>
          </template>
        </ElTableColumn>
        <ElTableColumn label="安装包" min-width="220">
          <template #default="{ row }">
            <div class="file-cell">
              <span class="file-name">{{ fileName(row.filePath) }}</span>
              <span class="text-xs text-g-500">{{ formatSize(row.fileSize) }}</span>
            </div>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="changelog" label="更新说明" min-width="220" show-overflow-tooltip />
        <ElTableColumn label="更新时间" width="170">
          <template #default="{ row }">{{ formatTimestamp(row.updatedAt || row.createdAt) }}</template>
        </ElTableColumn>
        <ElTableColumn label="操作" width="260" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" @click="download(row)">下载</ElButton>
            <ElButton link type="primary" :disabled="row.isCurrent" @click="setCurrent(row)">设为当前</ElButton>
            <ElButton link type="primary" @click="openEdit(row)">编辑</ElButton>
            <ElButton link type="danger" @click="remove(row)">删除</ElButton>
          </template>
        </ElTableColumn>
      </ElTable>
    </ElCard>

    <ElDialog v-model="visible" :title="form.id ? '编辑版本' : '上传新版本'" width="620">
      <ElForm label-width="90px">
        <ElFormItem label="版本名" required>
          <ElInput v-model.trim="form.versionName" maxlength="50" placeholder="如 1.0.1" />
        </ElFormItem>
        <ElFormItem label="版本号" required>
          <ElInputNumber v-model="form.versionCode" :min="1" :step="1" :precision="0" controls-position="right" style="width: 100%" />
        </ElFormItem>
        <ElFormItem label="APK 文件" required>
          <ElUpload
            :auto-upload="false"
            :limit="1"
            accept=".apk"
            :on-change="onFileChange"
            :on-remove="onFileRemove"
            :file-list="fileList"
          >
            <ElButton>选择 APK</ElButton>
          </ElUpload>
          <div v-if="form.filePath" class="text-xs text-g-500 mt-1">
            已上传：{{ fileName(form.filePath) }}（{{ formatSize(form.fileSize) }}）
          </div>
          <ElProgress v-if="uploadPercent >= 0" :percentage="uploadPercent" class="mt-2" />
        </ElFormItem>
        <ElFormItem label="更新说明">
          <ElInput v-model="form.changelog" type="textarea" :rows="3" maxlength="500" show-word-limit />
        </ElFormItem>
        <ElFormItem label="强制更新">
          <ElSwitch v-model="form.forceUpdate" />
        </ElFormItem>
        <ElFormItem label="设为当前">
          <ElSwitch v-model="form.isCurrent" />
          <span class="text-xs text-g-500 ml-2">设为当前后，登录页二维码和客户端检查更新都会指向这个版本</span>
        </ElFormItem>
      </ElForm>
      <template #footer>
        <ElButton @click="visible = false">取消</ElButton>
        <ElButton type="primary" :loading="saving" @click="submit">保存</ElButton>
      </template>
    </ElDialog>
  </div>
</template>

<script setup lang="ts">
  import { ElMessage, ElMessageBox } from 'element-plus'
  import { formatTimestamp } from '@/utils/time'
  import {
    deleteAppVersion,
    fetchAppVersionList,
    getApkDownloadUrl,
    getLatestApkUrl,
    saveAppVersion,
    setCurrentAppVersion,
    uploadAppApk
  } from '@/api/app/version'
  import type { AppVersionItem } from '@/api/app/version'

  defineOptions({ name: 'AppVersionManage' })

  const list = ref<AppVersionItem[]>([])
  const loading = ref(false)
  const latestUrl = getLatestApkUrl()

  const visible = ref(false)
  const saving = ref(false)
  const uploadPercent = ref(-1)
  const pendingFile = ref<File | null>(null)
  const fileList = ref<any[]>([])

  const form = reactive({
    id: '',
    versionName: '',
    versionCode: undefined as number | undefined,
    filePath: '',
    fileSize: 0,
    changelog: '',
    forceUpdate: false,
    isCurrent: false
  })

  async function load() {
    loading.value = true
    try {
      const res = await fetchAppVersionList({ page: 1, pageSize: 100 })
      list.value = res?.list || []
    } finally {
      loading.value = false
    }
  }

  function resetForm() {
    form.id = ''
    form.versionName = ''
    form.versionCode = undefined
    form.filePath = ''
    form.fileSize = 0
    form.changelog = ''
    form.forceUpdate = false
    form.isCurrent = false
    pendingFile.value = null
    fileList.value = []
    uploadPercent.value = -1
  }

  function openCreate() {
    resetForm()
    visible.value = true
  }

  function openEdit(row: AppVersionItem) {
    resetForm()
    form.id = row.id
    form.versionName = row.versionName
    form.versionCode = row.versionCode
    form.filePath = row.filePath
    form.fileSize = row.fileSize
    form.changelog = row.changelog
    form.forceUpdate = row.forceUpdate
    form.isCurrent = row.isCurrent
    visible.value = true
  }

  function onFileChange(f: any) {
    pendingFile.value = f.raw
    fileList.value = [f]
  }

  function onFileRemove() {
    pendingFile.value = null
    fileList.value = []
  }

  async function submit() {
    if (!form.versionName) {
      ElMessage.warning('请填写版本名')
      return
    }
    if (!form.versionCode || form.versionCode <= 0) {
      ElMessage.warning('请填写版本号')
      return
    }
    if (!pendingFile.value && !form.filePath) {
      ElMessage.warning('请选择 APK 文件')
      return
    }
    saving.value = true
    try {
      if (pendingFile.value) {
        uploadPercent.value = 0
        const up = await uploadAppApk(pendingFile.value, (p) => (uploadPercent.value = p))
        form.filePath = up.url || up.path
        form.fileSize = up.size || pendingFile.value.size
      }
      await saveAppVersion({
        id: form.id || undefined,
        versionName: form.versionName,
        versionCode: form.versionCode,
        filePath: form.filePath,
        fileSize: form.fileSize,
        changelog: form.changelog,
        forceUpdate: form.forceUpdate,
        isCurrent: form.isCurrent
      })
      ElMessage.success(form.id ? '版本已保存' : '版本已发布')
      visible.value = false
      await load()
    } catch (e: any) {
      ElMessage.error(e?.message || '保存失败')
    } finally {
      saving.value = false
      uploadPercent.value = -1
    }
  }

  async function setCurrent(row: AppVersionItem) {
    await setCurrentAppVersion(row.id)
    ElMessage.success('已设为当前版本')
    await load()
  }

  async function remove(row: AppVersionItem) {
    await ElMessageBox.confirm(`确定删除版本 ${row.versionName}（${row.versionCode}）？`, '删除版本', {
      type: 'warning'
    })
    await deleteAppVersion(row.id)
    ElMessage.success('已删除')
    await load()
  }

  function openUrl(url: string) {
    if (url) window.open(url, '_blank')
  }

  function download(row: AppVersionItem) {
    const url = getApkDownloadUrl(row.filePath)
    if (!url) {
      ElMessage.warning('该版本没有安装包文件')
      return
    }
    openUrl(url)
  }

  async function copy(text: string) {
    try {
      await navigator.clipboard.writeText(text)
      ElMessage.success('已复制')
    } catch {
      ElMessage.warning('复制失败，请手动复制')
    }
  }

  function fileName(path: string) {
    if (!path) return '-'
    const clean = path.split('?')[0]
    return clean.substring(clean.lastIndexOf('/') + 1) || clean
  }

  function formatSize(size: number) {
    if (!size) return ''
    if (size >= 1024 * 1024) return `${(size / 1024 / 1024).toFixed(1)} MB`
    if (size >= 1024) return `${(size / 1024).toFixed(1)} KB`
    return `${size} B`
  }

  onMounted(load)
</script>

<style scoped>
  .toolbar {
    display: flex;
    gap: 8px;
    margin-bottom: 12px;
  }
  .download-line {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 4px;
  }
  .download-line code {
    padding: 2px 8px;
    border-radius: 6px;
    background: #f0f3f8;
    color: #5a8dee;
    word-break: break-all;
  }
  .file-cell {
    display: flex;
    flex-direction: column;
    gap: 2px;
  }
  .file-name {
    word-break: break-all;
  }
</style>
