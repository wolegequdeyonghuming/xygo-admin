#!/usr/bin/env node
/**
 * dev-shot.mjs —— 本地页面截图与调试脚本
 *
 * 原理：前端 userStore 把持久化键写在 'user'，而路由守卫每次导航前会清掉这个键，
 * 直接注入 localStorage 无效。这里改成登录后通过 Vue 应用实例拿到 pinia，
 * 直接调用 store 的 setToken / setLoginStatus / setUserInfo，再让 router 导航到目标页。
 *
 * 用法：
 *   node scripts/dev-shot.mjs --path /admin/dashboard/console --out dashboard
 *   node scripts/dev-shot.mjs --path /order/manage/index --out order-list --js "..."
 */
import { spawn } from 'node:child_process'
import { mkdirSync, writeFileSync, rmSync } from 'node:fs'
import { resolve } from 'node:path'
import os from 'node:os'

const API = process.env.DSH_API || 'http://127.0.0.1:4096'
const WEB = process.env.DSH_WEB || 'http://127.0.0.1:3006'
const EDGE = process.env.DSH_EDGE || 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
const CDP_PORT = 9222
const USER = process.env.DSH_USER || 'admin'
const PASS = process.env.DSH_PASS || '123456'

function arg(name, def) {
  const i = process.argv.indexOf('--' + name)
  return i > -1 ? process.argv[i + 1] : def
}

const targetPath = arg('path', '/admin/dashboard/console')
const outName = arg('out', 'shot')
const extraJs = arg('js', '')
const tokenArg = arg('token', '')
const flutterMode = process.argv.includes('--flutter')
const clickArg = arg('click', '')
const hashArg = arg('hash', '')
const waitMs = Number(arg('wait', '1500'))
const width = Number(arg('width', '1600'))
const height = Number(arg('height', '900'))

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))

async function login() {
  const res = await fetch(API + '/admin/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username: USER, password: PASS })
  })
  const body = await res.json()
  if (body.code !== 0) throw new Error('登录失败: ' + body.message)
  const profile = await fetch(API + '/admin/auth/profile', {
    headers: { Authorization: 'Bearer ' + body.data.accessToken }
  }).then((r) => r.json())
  return { token: body.data, info: profile.data }
}

class CDP {
  constructor(ws) { this.ws = ws; this.seq = 0; this.pending = new Map(); this.logs = [] }
  static async connect(url) {
    const ws = new WebSocket(url)
    await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej })
    const c = new CDP(ws)
    ws.onmessage = (e) => {
      const msg = JSON.parse(e.data)
      if (msg.method === 'Network.responseReceived') {
        const r = msg.params.response
        if (!/localhost:3006/.test(r.url) && /admin|api/.test(r.url)) c.logs.push('[http ' + r.status + '] ' + r.url)
      } else if (msg.method === 'Runtime.consoleAPICalled') {
        const args = (msg.params.args || []).map((a) => a.value ?? a.description ?? '').join(' ')
        c.logs.push('[' + msg.params.type + '] ' + String(args).slice(0, 200))
      }
      if (msg.id && c.pending.has(msg.id)) {
        const { res, rej } = c.pending.get(msg.id)
        c.pending.delete(msg.id)
        msg.error ? rej(new Error(JSON.stringify(msg.error))) : res(msg.result)
      }
    }
    return c
  }
  send(method, params = {}, sessionId) {
    const id = ++this.seq
    const payload = { id, method, params }
    if (sessionId) payload.sessionId = sessionId
    this.ws.send(JSON.stringify(payload))
    return new Promise((res, rej) => this.pending.set(id, { res, rej }))
  }
  close() { this.ws.close() }
}

function injectScript(token, info) {
  const userInfo = {
    userId: info.id, userName: info.username, realName: info.realName, nickname: info.nickname,
    avatar: info.avatar, email: info.email, mobile: info.mobile, roles: info.roles,
    isSuper: info.isSuper, deptId: info.deptId, deptName: info.deptName,
    postNames: info.postNames, buttons: info.buttons
  }
  const payload = JSON.stringify({ accessToken: token.accessToken, refreshToken: token.refreshToken, userInfo })
  return `(() => {
    const p = ${payload};
    const appEl = document.querySelector('#app');
    const app = appEl && appEl.__vue_app__;
    if (!app) return 'no-app';
    const prov = app._context.provides;
    let pinia = null, router = null;
    for (const k of Reflect.ownKeys(prov)) {
      const v = prov[k];
      if (v && v._s && v._s.get) pinia = v;
      if (v && typeof v.push === 'function' && v.currentRoute) router = v;
    }
    if (!pinia || !router) return 'no-pinia';
    const u = pinia._s.get('userStore');
    u.setToken(p.accessToken, p.refreshToken);
    u.setUserInfo(p.userInfo);
    u.setLoginStatus(true);
    sessionStorage.setItem('dsh-boot', '1');
    router.push(${JSON.stringify(targetPath)});
    return 'ok';
  })()`
}

async function run() {
  const { token, info } = await login()
  const userDir = resolve(os.tmpdir(), 'dsh-edge-' + Date.now())
  mkdirSync(userDir, { recursive: true })
  const proc = spawn(EDGE, [
    '--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check',
    '--remote-debugging-port=' + CDP_PORT, '--user-data-dir=' + userDir,
    '--window-size=' + width + ',' + height, 'about:blank'
  ], { stdio: 'ignore' })

  await sleep(2500)
  const vres = await fetch('http://127.0.0.1:' + CDP_PORT + '/json/version').then((r) => r.json())
  const browser = await CDP.connect(vres.webSocketDebuggerUrl)
  const { targetId } = await browser.send('Target.createTarget', { url: 'about:blank' })
  const { sessionId } = await browser.send('Target.attachToTarget', { targetId, flatten: true })

  await browser.send('Page.enable', {}, sessionId)
  await browser.send('Runtime.enable', {}, sessionId)
  await browser.send('Network.enable', {}, sessionId)
  await browser.send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false }, sessionId)

  await browser.send('Page.navigate', { url: WEB + '/' }, sessionId)
  await sleep(3000)

  if (flutterMode || tokenArg) {
    // Flutter Web 调试：把 token 写进 shared_preferences 的 localStorage，重载后直接进首页
    const flutterToken = flutterMode ? token.accessToken : tokenArg
    const hashPart = hashArg ? "location.hash = '" + hashArg + "';" : ''
    const flutterJs = '(async () => { localStorage.setItem(\'flutter.access_token\', JSON.stringify("' + flutterToken + '")); localStorage.setItem(\'flutter.server_base_url\', JSON.stringify("http://127.0.0.1:4096/admin")); ' + hashPart + ' location.reload(); return "reloaded"; })()'
    const fr = await browser.send('Runtime.evaluate', { expression: flutterJs, returnByValue: true }, sessionId)
    console.log('[flutter-token]', fr.result && fr.result.value)
  }
  const inject = await browser.send('Runtime.evaluate', { expression: injectScript(token, info), returnByValue: true }, sessionId)
  console.log('[inject]', inject.result && inject.result.value, inject.exceptionDetails ? JSON.stringify(inject.exceptionDetails).slice(0, 200) : '')
  await sleep(waitMs + 2500)

  if (clickArg) {
    const [cx, cy] = clickArg.split(',').map(Number)
    await browser.send('Input.dispatchMouseEvent', { type: 'mousePressed', x: cx, y: cy, button: 'left', clickCount: 1 }, sessionId)
    await browser.send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: cx, y: cy, button: 'left', clickCount: 1 }, sessionId)
    await sleep(2500)
  }

  if (extraJs) {
    const r1 = await browser.send('Runtime.evaluate', { expression: extraJs, awaitPromise: true, returnByValue: true }, sessionId)
    if (r1.exceptionDetails) console.log('[warn] 附加脚本异常:', JSON.stringify(r1.exceptionDetails).slice(0, 300))
    else console.log('[js]', JSON.stringify(r1.result && r1.result.value).slice(0, 600))
    await sleep(waitMs)
  }

  const state = await browser.send('Runtime.evaluate', {
    expression: 'JSON.stringify({hash: location.hash, title: document.title})',
    returnByValue: true
  }, sessionId)
  console.log('[state]', state.result && state.result.value)

  const shot = await browser.send('Page.captureScreenshot', { format: 'png' }, sessionId)
  const outDir = resolve('artifacts/screenshots')
  mkdirSync(outDir, { recursive: true })
  const outFile = resolve(outDir, outName + '.png')
  writeFileSync(outFile, Buffer.from(shot.data, 'base64'))
  console.log('screenshot:', outFile)

  if (process.env.DSH_ALL_LOGS) {
    console.log('[all-logs]\n' + browser.logs.slice(-60).join('\n'))
  } else {
    const bad = browser.logs.filter((l) => /[45][0-9][0-9]|error/i.test(l))
    if (bad.length) console.log('[issues]\n' + bad.slice(-20).join('\n'))
  }

  browser.close()
  try { proc.kill() } catch {}
  try { rmSync(userDir, { recursive: true, force: true }) } catch {}
}

run().catch((e) => { console.error('失败:', e.message); process.exit(1) })