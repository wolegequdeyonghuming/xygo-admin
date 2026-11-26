// +----------------------------------------------------------------------
// | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
// +----------------------------------------------------------------------
// | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
// +----------------------------------------------------------------------
// | Licensed ( https://opensource.org/licenses/MIT )
// +----------------------------------------------------------------------
// | Author: 喜羊羊 <751300685@qq.com>
// +----------------------------------------------------------------------

/**
 * 订单配置接口
 * @module api/order/config
 */
import { adminRequest } from '@/utils/http'
import type { ExportTemplate, NotifyRule } from './types'

/** 导出模板列表 */
export function fetchTemplateList() {
  return adminRequest.get<{ list: ExportTemplate[] }>({ url: '/order/template/list' })
}

/** 上传模板登记 */
export function uploadTemplate(params: { attachmentId: string; name: string; remark?: string }) {
  return adminRequest.post<ExportTemplate>({ url: '/order/template/upload', params })
}

/** 启用模板 */
export function enableTemplate(id: string) {
  return adminRequest.post({ url: '/order/template/enable', params: { id } })
}

/** 删除模板 */
export function deleteTemplate(id: string) {
  return adminRequest.post({ url: '/order/template/delete', params: { id } })
}

/** 下载模板 */
export function downloadTemplate(id?: string) {
  return adminRequest.get<Blob>({
    url: '/order/template/download',
    params: id ? { id } : {},
    responseType: 'blob'
  })
}

/** 通知规则列表 */
export function fetchNotifyRules() {
  return adminRequest.get<{ list: NotifyRule[] }>({ url: '/order/notify/rule/list' })
}

/** 保存通知规则 */
export function saveNotifyRule(params: any) {
  return adminRequest.post({ url: '/order/notify/rule/save', params })
}
/** 读取订单配置 */
export function fetchOrderConfig() {
  return adminRequest.get<{
    roles: { id: string; name: string; key: string }[]
    perms: { roleKey: string; permKey: string; canOperate: number }[]
    scopes: { roleKey: string; scopeType: string; statusFilter: string }[]
  }>({ url: '/order/config' })
}

/** 保存数据范围 */
export function saveScopeConfig(params: { roleKey: string; scopeType: string; statusFilter?: string }) {
  return adminRequest.post({ url: '/order/config/scope/save', params })
}

/** 保存权限 */
export function savePermConfig(items: { roleKey: string; permKey: string; canOperate: number }[]) {
  return adminRequest.post({ url: '/order/config/perm/save', params: { items } })
}
/** 批量保存数据范围 */
export function saveScopeBatch(items: { roleKey: string; scopeType: string; statusFilter?: string }[]) {
  return adminRequest.post({ url: '/order/config/scope/batch-save', params: { items } })
}
