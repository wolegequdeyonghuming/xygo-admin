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
 * 订单接口
 * @module api/order/manage
 */
import { adminRequest } from '@/utils/http'
import type {
  AgentOption,
  BoardAgent,
  ExportTemplate,
  MyPermResult,
  NotifyRule,
  OrderCommentItem,
  OrderDetail,
  OrderFlowItem,
  OrderListResult
} from './types'

/** 订单列表 */
export function fetchOrderList(params: any) {
  return adminRequest.get<OrderListResult>({ url: '/order/list', params })
}

/** 订单详情 */
export function fetchOrderDetail(id: string) {
  return adminRequest.get<OrderDetail>({ url: '/order/view', params: { id } })
}

/** 流程流水 */
export function fetchOrderFlow(orderId: string) {
  return adminRequest.get<{ list: OrderFlowItem[] }>({ url: '/order/flow/list', params: { orderId } })
}

/** 评论列表 */
export function fetchOrderComments(orderId: string) {
  return adminRequest.get<{ list: OrderCommentItem[] }>({
    url: '/order/comment/list',
    params: { orderId }
  })
}

/** 新增评论 */
export function addOrderComment(params: { orderId: string; content: string; step?: string }) {
  return adminRequest.post({ url: '/order/comment/add', params })
}

/** 删除评论 */
export function deleteOrderComment(id: string) {
  return adminRequest.post({ url: '/order/comment/delete', params: { id } })
}

/** 录单保存 */
export function saveOrderRecord(params: any) {
  return adminRequest.post<{ id: string }>({ url: '/order/record/save', params })
}

/** 派单 */
export function dispatchOrder(params: { id: string; agentId: number; remark?: string }) {
  return adminRequest.post({ url: '/order/dispatch', params })
}

/** 改派 */
export function reassignOrder(params: { id: string; agentId: number; remark?: string }) {
  return adminRequest.post({ url: '/order/reassign', params })
}

/** 派单看板 */
export function fetchDispatchBoard() {
  return adminRequest.get<{ list: BoardAgent[] }>({ url: '/order/dispatch/board' })
}

/** 预约 */
export function saveOrderAppoint(params: any) {
  return adminRequest.post({ url: '/order/appoint', params })
}

/** 上门 */
export function saveOrderVisit(params: any) {
  return adminRequest.post({ url: '/order/visit', params })
}

/** 话务处理 */
export function handleOrder(params: any) {
  return adminRequest.post({ url: '/order/handle', params })
}

/** 激活 */
export function reopenOrder(params: { id: string; remark?: string }) {
  return adminRequest.post({ url: '/order/reopen', params })
}

/** 状态互转 */
export function changeOrderArchive(params: { id: string; toStatus: number; remark?: string }) {
  return adminRequest.post({ url: '/order/archive/change', params })
}

/** 修改订单 */
export function adminSaveOrder(params: any) {
  return adminRequest.post({ url: '/order/admin/save', params })
}

/** 删除订单 */
export function deleteOrder(params: { id: string; remark?: string }) {
  return adminRequest.post({ url: '/order/delete', params })
}

/** 收单员列表 */
export function fetchAgents() {
  return adminRequest.get<{ list: AgentOption[] }>({ url: '/order/agents' })
}

/** 导出订单 */
export function exportOrders(params: any) {
  return adminRequest.get<Blob>({
    url: '/order/export',
    params: { ...params, page: 1, pageSize: 100 },
    responseType: 'blob'
  })
}

/** 我的权限 */
export function fetchMyPerm() {
  return adminRequest.get<MyPermResult>({ url: '/order/my-perm' })
}

/** 附件下载地址 */
export function buildAttachmentUrl(orderId: string, attachmentId: string) {
  return `/admin/order/attachment/download?orderId=${orderId}&attachmentId=${attachmentId}`
}