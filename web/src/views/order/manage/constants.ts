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
 * 订单状态与动作常量
 * @module views/order/manage/constants
 */

/** 订单状态 */
export const ORDER_STATUS = {
  PENDING_DISPATCH: 10,
  PENDING_APPOINT: 20,
  PENDING_VISIT: 30,
  PENDING_HANDLE: 40,
  PENDING_FOLLOW: 50,
  CLOSED: 60,
  COMPLETED: 90
} as const

/** 状态名称 */
export const ORDER_STATUS_NAME: Record<number, string> = {
  [ORDER_STATUS.PENDING_DISPATCH]: '待派单',
  [ORDER_STATUS.PENDING_APPOINT]: '待预约',
  [ORDER_STATUS.PENDING_VISIT]: '待上门',
  [ORDER_STATUS.PENDING_HANDLE]: '待话务处理',
  [ORDER_STATUS.PENDING_FOLLOW]: '待跟进',
  [ORDER_STATUS.CLOSED]: '未成交',
  [ORDER_STATUS.COMPLETED]: '已完成'
}

/** 状态标签类型 */
export const ORDER_STATUS_TAG: Record<number, 'info' | 'warning' | 'danger' | 'success'> = {
  [ORDER_STATUS.PENDING_DISPATCH]: 'info',
  [ORDER_STATUS.PENDING_APPOINT]: 'warning',
  [ORDER_STATUS.PENDING_VISIT]: 'warning',
  [ORDER_STATUS.PENDING_HANDLE]: 'danger',
  [ORDER_STATUS.PENDING_FOLLOW]: 'info',
  [ORDER_STATUS.CLOSED]: 'info',
  [ORDER_STATUS.COMPLETED]: 'success'
}

/** 预约结果 */
export const APPOINT_RESULT_NAME: Record<number, string> = {
  0: '',
  1: '成功',
  2: '失败'
}

/** 上门结果 */
export const VISIT_RESULT_NAME: Record<number, string> = {
  0: '',
  1: '成交',
  2: '未成交'
}

/** 动作按钮文案 */
export const ACTION_LABEL: Record<string, string> = {
  recordUpdate: '修改资料',
  dispatch: '派单',
  reassign: '改派',
  appoint: '预约',
  visit: '上门',
  visitUpdate: '补充上门信息',
  handle: '处理',
  reopen: '激活',
  archiveChange: '状态互转',
  delete: '删除',
  adminEdit: '修改'
}

/** 操作列按钮展示顺序 */
export const ACTION_ORDER = [
  'recordUpdate',
  'dispatch',
  'reassign',
  'appoint',
  'visit',
  'visitUpdate',
  'handle',
  'reopen',
  'archiveChange',
  'delete',
  'adminEdit'
]
/** 订单列表页可选状态，待跟进与未成交走独立页面 */
export const LIST_STATUS_ENTRIES = Object.entries(ORDER_STATUS_NAME).filter(
  ([key]) => ![ORDER_STATUS.PENDING_FOLLOW, ORDER_STATUS.CLOSED].includes(Number(key) as never)
)

/** 订单列表默认状态 */
export const LIST_DEFAULT_STATUSES = [
  ORDER_STATUS.PENDING_DISPATCH,
  ORDER_STATUS.PENDING_APPOINT,
  ORDER_STATUS.PENDING_VISIT,
  ORDER_STATUS.PENDING_HANDLE,
  ORDER_STATUS.COMPLETED
]