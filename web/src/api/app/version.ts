/**
 * APP 版本管理 API
 * @module api/app/version
 */
import { adminRequest } from '@/utils/http'

export interface AppVersionItem {
  id: string
  versionName: string
  versionCode: number
  filePath: string
  fileSize: number
  changelog: string
  forceUpdate: boolean
  isCurrent: boolean
  createdAt: number
  updatedAt: number
}

export interface AppVersionSaveParams {
  id?: string
  versionName: string
  versionCode: number
  filePath: string
  fileSize?: number
  changelog?: string
  forceUpdate?: boolean
  isCurrent?: boolean
}

/** 版本列表 */
export function fetchAppVersionList(params: { page?: number; pageSize?: number } = {}) {
  return adminRequest.get<{ list: AppVersionItem[]; total: number; page: number; pageSize: number }>({
    url: '/app/version/list',
    params
  })
}

/** 新增/编辑版本 */
export function saveAppVersion(params: AppVersionSaveParams) {
  return adminRequest.post<{ id: string }>({ url: '/app/version/save', params })
}

/** 删除版本 */
export function deleteAppVersion(id: string) {
  return adminRequest.post({ url: '/app/version/delete', params: { id } })
}

/** 设为当前版本 */
export function setCurrentAppVersion(id: string) {
  return adminRequest.post({ url: '/app/version/setCurrent', params: { id } })
}

/** 上传 APK */
export function uploadAppApk(file: File, onProgress?: (percent: number) => void) {
  const formData = new FormData()
  formData.append('file', file)
  return adminRequest.post<{ url: string; path: string; size: number }>({
    url: '/app/version/upload',
    data: formData,
    headers: { 'Content-Type': 'multipart/form-data' },
    showErrorMessage: true,
    onUploadProgress: (e: any) => {
      if (e.total && onProgress) onProgress(Math.round((e.loaded * 100) / e.total))
    }
  } as any)
}

/** 最新 APK 下载地址（公开，登录页二维码指向此地址） */
export function getLatestApkUrl() {
  return `${window.location.origin}/admin/app/version/getLatest`
}

/** 某个版本文件的下载地址 */
export function getApkDownloadUrl(filePath: string) {
  if (!filePath) return ''
  if (/^https?:\/\//i.test(filePath)) return filePath
  return `${window.location.origin}${filePath.startsWith('/') ? '' : '/'}${filePath}`
}
