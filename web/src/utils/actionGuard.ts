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
 * 操作防抖与防重复提交
 * @module utils/actionGuard
 */
import { ref } from 'vue'

/**
 * 统一的操作守护：同一个 key 在执行中或冷却期内不会重复触发
 */
export function useActionGuard() {
  const loading = ref(false)
  const running = new Set<string>()

  async function run<T>(key: string, fn: () => Promise<T>, cooldown = 400): Promise<T | undefined> {
    if (running.has(key)) return undefined
    running.add(key)
    loading.value = true
    try {
      return await fn()
    } finally {
      setTimeout(() => running.delete(key), cooldown)
      if (running.size === 0) loading.value = false
    }
  }

  /** 当前 key 是否执行中 */
  const isRunning = (key: string) => running.has(key)

  return { run, loading, isRunning }
}
