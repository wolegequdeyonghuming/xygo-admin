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
 * 订单模块类型定义
 * @module api/order/types
 */

/** 可执行动作 */
export interface OrderAction {
  code: string
  label: string
  enabled: boolean
  reason?: string
}

/** 订单列表项 */
export interface OrderListItem {
  id: string
  orderNo: string
  orderStatus: number
  statusName: string
  customerName: string
  contactPhone: string
  area: number
  areaLabel: string
  businessType: string
  scheduleDate?: string | null
  visitDate?: string | null
  appointResult: number
  visitResult: number
  telemarketerId: number
  telemarketerName: string
  agentId: number
  agentName: string
  handlerId: number
  handlerName: string
  updatedAt: number
  createdAt: number
  actions: OrderAction[]
}

/** 订单详情 */
export interface OrderDetail extends OrderListItem {
  availableTimeDesc: string
  installAddress: string
  expiryDate: string
  primaryTelNo: string
  appointTime?: string | null
  appointDesc: string
  visitFailReason: string
  dealtBusinessType: string
  portingStatus: string
  customerRealName: string
  customerIdNumber: string
  paidAmount: number
  isRuralOrder: number
  newPhoneNo: string
  deviceSerial: string
  broadbandAccount: string
  isCompleted: number
  subsidyAmount: number
  agencyNo: string
  isNew: string
  attachmentId: string
  archiveReason: string
  archiveRemark: string
  remark: string
  createdBy: number
  dispatcherId: number
  dispatcherName: string
}

/** 列表响应 */
export interface OrderListResult {
  list: OrderListItem[]
  page: number
  pageSize: number
  total: number
}

/** 流程流水 */
export interface OrderFlowItem {
  id: string
  action: string
  actionName: string
  fromStatus: number
  toStatus: number
  operatorId: number
  operatorName: string
  ownerId: number
  targetUserId: number
  remark: string
  payload: string
  createdAt: number
}

/** 评论 */
export interface OrderCommentItem {
  id: string
  userId: number
  userName: string
  content: string
  createdAt: number
}

/** 派单看板订单 */
export interface BoardOrder {
  id: string
  orderNo: string
  customerName: string
  orderStatus: number
  statusName: string
  appointTime?: string | null
  visitDate?: string | null
  area: number
  areaLabel: string
}

/** 派单看板收单员 */
export interface BoardAgent {
  agentId: number
  agentName: string
  pendingCount: number
  orders: BoardOrder[]
}

/** 收单员选项 */
export interface AgentOption {
  id: number
  name: string
}

/** 我的权限 */
export interface MyPermResult {
  perms: Record<string, boolean>
}

/** 导出模板 */
export interface ExportTemplate {
  id: string
  name: string
  attachmentId: string
  columnMap: string
  isEnabled: number
  remark: string
  updatedAt: number
}

/** 通知规则 */
export interface NotifyRule {
  id: string
  action: string
  actionName: string
  enabled: number
  receiverJson: string
  titleTemplate: string
  contentTemplate: string
  remark: string
}
