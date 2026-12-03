<!-- +----------------------------------------------------------------------
  | XYGo Admin [ Vue3 + GoFrame 企业级中后台管理系统 ]
  +----------------------------------------------------------------------
  | Copyright (c) 2026 大连星韵网络科技有限公司 All rights reserved.
  +----------------------------------------------------------------------
  | Licensed ( https://opensource.org/licenses/MIT )
  +----------------------------------------------------------------------
  | Author: 喜羊羊 <751300685@qq.com>
  +---------------------------------------------------------------------- -->
<!-- 通用用户手册查看组件：左侧章节目录 + 右侧 Markdown 正文 -->
<template>
  <main class="manual-page px-4 pb-4 pt-4">
    <div class="max-w-[1400px] mx-auto flex gap-4 lg:gap-6 items-start">
      <!-- 左侧章节目录 -->
      <aside
        class="hidden lg:flex flex-col w-52 flex-shrink-0 sticky top-[88px] self-start"
      >
        <div
          class="bg-white/60 backdrop-blur-lg rounded-[24px] shadow-clay-card border border-[#d1d9e6]/40 p-3"
        >
          <h4 class="text-[10px] font-black text-clay-muted uppercase tracking-[0.1em] mb-2 px-2"
            >本章目录</h4
          >
          <ul v-if="headings.length" class="manual-toc sidebar-scroll">
            <li
              v-for="h in headings"
              :key="h.id"
              :data-id="h.id"
              :class="[
                'manual-toc-item',
                'level-' + h.level,
                { active: activeId === h.id }
              ]"
              @click="goTo(h.id)"
            >
              {{ h.text }}
            </li>
          </ul>
          <p v-else class="text-xs text-clay-muted px-2 py-1">解析中…</p>
        </div>
      </aside>

      <!-- 正文 -->
      <article class="flex-1 min-w-0">
        <div
          ref="contentRef"
          class="bg-white/60 backdrop-blur-lg rounded-[24px] shadow-clay-card border border-[#d1d9e6]/40 p-8 lg:p-10"
        >
          <header class="mb-8 pb-6 border-b border-[#d1d9e6]/40">
            <h1
              class="font-heading font-black text-2xl lg:text-3xl text-clay-foreground mb-3 leading-tight"
            >
              {{ title }}
            </h1>
            <p v-if="description" class="mt-2 text-sm text-clay-muted leading-relaxed">{{
              description
            }}</p>
          </header>

          <div class="doc-markdown-body">
            <MdPreview
              :model-value="markdown"
              :editor-id="previewId"
              preview-theme="github"
              code-theme="atom"
              :noMermaid="true"
              :noKatex="true"
            />
          </div>
        </div>
      </article>
    </div>
  </main>
</template>

<script setup lang="ts">
  import { nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
  import { MdPreview } from 'md-editor-v3'
  import 'md-editor-v3/lib/preview.css'

  defineOptions({ name: 'ManualViewer' })

  withDefaults(
    defineProps<{
      title: string
      markdown: string
      description?: string
    }>(),
    {
      description: ''
    }
  )

  interface Heading {
    id: string
    text: string
    level: number
  }

  const previewId = 'manual-preview'
  const contentRef = ref<HTMLElement>()
  const headings = ref<Heading[]>([])
  const activeId = ref('')

  let observer: IntersectionObserver | null = null

  /** 从渲染后的 Markdown 里收集标题，生成目录锚点 */
  function collectHeadings() {
    const root = contentRef.value?.querySelector('.md-editor-preview')
    if (!root) return false
    const els = Array.from(root.querySelectorAll('h1, h2, h3, h4')) as HTMLElement[]
    if (!els.length) return false

    headings.value = els.map((el, index) => {
      const text = (el.textContent || '').trim()
      let id = el.id
      if (!id) {
        id = `manual-h-${index}`
        el.id = id
      }
      el.style.scrollMarginTop = '88px'
      return { id, text, level: Number(el.tagName.substring(1)) }
    })
    activeId.value = headings.value[0]?.id || ''

    observer?.disconnect()
    observer = new IntersectionObserver(
      (entries) => {
        const visible = entries
          .filter((e) => e.isIntersecting)
          .sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top)
        if (visible.length) {
          activeId.value = visible[0].target.id
        }
      },
      { rootMargin: '-80px 0px -65% 0px', threshold: 0 }
    )
    els.forEach((el) => observer?.observe(el))
    return true
  }

  /** 找最近的可滚动祖先（页面滚动区在外层 main 上，不是 window） */
  function findScrollParent(el: HTMLElement): HTMLElement | null {
    let node: HTMLElement | null = el.parentElement
    while (node) {
      const style = getComputedStyle(node)
      const scrollable =
        (style.overflowY === 'auto' || style.overflowY === 'scroll' || style.overflowY === 'overlay') &&
        node.scrollHeight > node.clientHeight + 10
      if (scrollable) return node
      node = node.parentElement
    }
    return null
  }

  /** 点击目录跳转到对应章节 */
  function goTo(id: string) {
    activeId.value = id
    let el = document.getElementById(id)
    if (!el) {
      // 兜底：按目录文本在正文里找同名标题
      const text = headings.value.find((h) => h.id === id)?.text || ''
      const all = Array.from(document.querySelectorAll('.md-editor-preview h1, .md-editor-preview h2, .md-editor-preview h3, .md-editor-preview h4')) as HTMLElement[]
      el = all.find((h) => (h.textContent || '').trim() === text) || null
      if (el) el.id = id
    }
    if (!el) return

    const scrollParent = findScrollParent(el)
    if (!scrollParent) {
      el.scrollIntoView({ behavior: 'smooth', block: 'start' })
      return
    }
    const targetTop =
      scrollParent.scrollTop + el.getBoundingClientRect().top - scrollParent.getBoundingClientRect().top - 110
    scrollParent.scrollTo({ top: Math.max(targetTop, 0), behavior: 'smooth' })

    // 目录自身滚动，让高亮项留在可视区
    window.setTimeout(() => {
      const item = document.querySelector('.manual-toc-item.active') as HTMLElement | null
      const ul = document.querySelector('.manual-toc') as HTMLElement | null
      if (!item || !ul) return
      const r = item.getBoundingClientRect()
      const w = ul.getBoundingClientRect()
      if (r.top < w.top || r.bottom > w.bottom) {
        ul.scrollTop += r.top - w.top - (w.height - r.height) / 2
      }
    }, 120)
  }

  onMounted(async () => {
    await nextTick()
    // MdPreview 异步渲染，没拿到标题就重试几次
    let tries = 0
    const timer = window.setInterval(() => {
      tries += 1
      if (collectHeadings() || tries > 20) {
        window.clearInterval(timer)
      }
    }, 150)
  })

  onBeforeUnmount(() => {
    observer?.disconnect()
  })
</script>

<style lang="scss" scoped>
  .doc-markdown-body :deep(img) {
    display: block;
    max-width: 100%;
    margin: 14px auto;
    border-radius: 12px;
    border: 1px solid #e3e8f0;
    box-shadow: 0 6px 18px rgba(50, 50, 93, 0.08);
  }

  .text-clay-foreground {
    color: #32325d;
  }
  .text-clay-muted {
    color: #8898aa;
  }
  .font-heading {
    font-family: 'Nunito', 'PingFang SC', sans-serif;
  }

  .shadow-clay-card {
    box-shadow:
      16px 16px 32px rgba(165, 175, 190, 0.3),
      -10px -10px 24px rgba(255, 255, 255, 0.9),
      inset 6px 6px 12px rgba(90, 141, 238, 0.03),
      inset -6px -6px 12px rgba(255, 255, 255, 1);
  }

  .sidebar-scroll {
    scrollbar-width: thin;
    scrollbar-color: transparent transparent;
    transition: scrollbar-color 0.3s;

    &:hover {
      scrollbar-color: rgba(165, 175, 190, 0.35) transparent;
    }
    &::-webkit-scrollbar {
      width: 4px;
    }
    &::-webkit-scrollbar-track {
      background: transparent;
    }
    &::-webkit-scrollbar-thumb {
      background: transparent;
      border-radius: 99px;
    }
    &:hover::-webkit-scrollbar-thumb {
      background: rgba(165, 175, 190, 0.4);
    }
    &::-webkit-scrollbar-thumb:hover {
      background: rgba(130, 145, 165, 0.5);
    }
  }

  /* ===== 左侧目录 ===== */
  .manual-toc {
    list-style: none;
    margin: 0;
    padding: 0;
    max-height: calc(100vh - 190px);
    overflow-y: auto;

    .manual-toc-item {
      font-size: 12.5px;
      line-height: 1.5;
      color: #8898aa;
      padding: 5px 8px;
      border-radius: 8px;
      border-left: 2px solid transparent;
      cursor: pointer;
      transition: all 0.2s;
      word-break: break-word;

      &:hover {
        color: #5a8dee;
        background: rgba(90, 141, 238, 0.05);
      }

      &.active {
        color: #5a8dee;
        background: rgba(90, 141, 238, 0.08);
        border-left-color: #5a8dee;
        font-weight: 700;
      }

      &.level-2 {
        padding-left: 8px;
      }
      &.level-3 {
        padding-left: 20px;
        font-size: 12px;
      }
      &.level-4 {
        padding-left: 32px;
        font-size: 12px;
        color: #a3adbd;
      }
    }
  }

  /* ===== Markdown 内容样式 ===== */
  .doc-markdown-body {
    max-width: 100%;
    overflow: hidden;
    word-break: break-word;

    :deep(.md-editor) {
      background: transparent;
    }
    :deep(.md-editor-preview-wrapper) {
      padding: 0;
      max-width: 100%;
      overflow: hidden;
    }
    :deep(.md-editor-preview) {
      font-size: 15px;
      line-height: 1.8;
      color: #32325d;
      max-width: 100%;
      overflow-wrap: break-word;
      word-break: break-word;

      h1,
      h2,
      h3,
      h4,
      h5,
      h6 {
        font-family: 'Nunito', 'PingFang SC', sans-serif;
        font-weight: 800;
        color: #32325d;
        margin-top: 1.5em;
        margin-bottom: 0.5em;
      }
      h1 {
        font-size: 1.75em;
      }
      h2 {
        font-size: 1.4em;
        padding-bottom: 0.3em;
        border-bottom: 2px solid #eef2f7;
      }
      h3 {
        font-size: 1.15em;
      }
      p {
        max-width: 75ch;
      }
      ul,
      ol {
        max-width: 75ch;
      }
      a {
        color: #5a8dee;
        text-decoration: none;
        &:hover {
          text-decoration: underline;
        }
      }
      code:not([class*='language-']) {
        background: #f0f3f8;
        padding: 2px 6px;
        border-radius: 6px;
        font-size: 0.9em;
        color: #e74c3c;
      }
      pre {
        border-radius: 12px;
        overflow-x: auto;
        max-width: 100%;
      }
      blockquote {
        border-left: 4px solid #5a8dee;
        background: #f8faff;
        padding: 12px 16px;
        border-radius: 0 12px 12px 0;
        color: #8898aa;
        max-width: 75ch;
      }
      table {
        border-collapse: collapse;
        width: 100%;
        max-width: 100%;
        overflow-x: auto;
        display: block;
        th,
        td {
          border: 1px solid #eef2f7;
          padding: 8px 12px;
        }
        th {
          background: #f8faff;
          font-weight: 700;
        }
      }
      img {
        border-radius: 12px;
        max-width: 100%;
      }
    }
  }
</style>
