const VIDEO = /\.(mp4|webm|ogg)(?:$|[?#])/i
const PDF = /\.pdf(?:$|[?#])/i

const escapeHtml = (text) => String(text)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')

const indentOf = (line) => {
    const m = line.match(/^[ \t]*/)
    return m ? m[0].replace(/\t/g, '  ').length : 0
}

const labelOf = (line) => line.trim()
    .replace(/^root\(\((.*)\)\)$/, '$1')
    .replace(/^\(\((.*)\)\)$/, '$1')
    .replace(/^\[(.*)\]$/, '$1')

/** 把缩进大纲收成树。第一行没有缩进时作为根。 */
export function parseMindOutline(source) {
    const lines = String(source || '').split(/\r?\n/).filter(line => line.trim())
    if (!lines.length) return null
    const root = {text: labelOf(lines[0]), children: []}
    const stack = [{indent: indentOf(lines[0]), node: root}]
    for (const line of lines.slice(1)) {
        const indent = indentOf(line)
        const node = {text: labelOf(line), children: []}
        while (stack.length > 1 && indent <= stack[stack.length - 1].indent) stack.pop()
        stack[stack.length - 1].node.children.push(node)
        stack.push({indent, node})
    }
    return root
}

const renderBranch = (node, root) => {
    const kids = node.children.length
        ? `<div class="md-mind-kids">${node.children.map(child =>
            `<div class="md-mind-kid">${renderBranch(child, false)}</div>`).join('')}</div>`
        : ''
    const tone = root ? ' md-mind-label-root' : ''
    return `<div class="md-mind-branch"><span class="md-mind-label${tone}">${escapeHtml(node.text)}</span>${kids}</div>`
}

export function renderMindmap(source) {
    const root = parseMindOutline(source)
    if (!root) return '<p class="md-mindmap-empty">脑图内容为空</p>'
    return `<div class="md-mindmap" data-test="md-mindmap" role="img" aria-label="${escapeHtml(root.text)}">${renderBranch(root, true)}</div>`
}

const mindSource = (info, content) => {
    const lang = (info || '').trim().split(/\s+/)[0]
    if (lang === 'mindmap' || lang === '脑图' || lang === '思维导图') return content
    if (lang === 'mermaid' && content.trim().startsWith('mindmap')) {
        return content.replace(/^\s*mindmap\s*\n?/, '')
    }
    return null
}

const mediaTitle = (raw, fallback) => {
    const text = String(raw || '').replace(/\.[^.]+$/, '').trim()
    return text || fallback
}

/** 阅读页和编辑预览共用：视频铺满正文，自定义控件，不露出原始地址。 */
export function renderVideoPlayer(src, title) {
    const label = mediaTitle(title, '视频')
    return `<div class="md-player" data-test="md-video-player">`
        + `<div class="md-player-head"><span class="md-player-mark" aria-hidden="true"></span>`
        + `<span class="md-player-title">${escapeHtml(label)}</span></div>`
        + `<video class="md-video" data-test="md-video" playsinline preload="metadata"`
        + ` src="${escapeHtml(src)}" title="${escapeHtml(label)}"></video>`
        + `<div class="md-player-bar" data-test="md-video-controls">`
        + `<button type="button" class="md-player-btn" data-act="play">播放</button>`
        + `<span class="md-player-time">0:00 / 0:00</span>`
        + `<input class="md-player-seek" type="range" min="0" max="1000" value="0" aria-label="进度"/>`
        + `<button type="button" class="md-player-btn" data-act="mute">静音</button>`
        + `<button type="button" class="md-player-btn" data-act="full">全屏</button>`
        + `</div></div>`
}

/** PDF 链接渲染成原页阅读器，地址写在 data-src 里，页面上不展示存储路径。 */
export function renderPdfViewer(src, title) {
    const label = mediaTitle(title, 'PDF')
    return `<div class="md-pdf" data-test="md-pdf" data-src="${escapeHtml(src)}">`
        + `<div class="md-pdf-head"><span class="md-pdf-title">${escapeHtml(label)}</span>`
        + `<a class="md-pdf-open" href="${escapeHtml(src)}" target="_blank" rel="noreferrer">打开原 PDF</a></div>`
        + `<div class="md-pdf-pages" data-test="md-pdf-pages"><p class="md-pdf-status">正在载入原 PDF…</p></div>`
        + `</div>`
}

const linkText = (tokens, openIdx) => {
    let text = ''
    for (let i = openIdx + 1; i < tokens.length && tokens[i].type !== 'link_close'; i++) {
        if (tokens[i].content) text += tokens[i].content
    }
    return text
}

const mediaHref = (token) => token && token.attrGet ? (token.attrGet('href') || token.attrGet('src') || '') : ''

/** 阅读页把 mp4 等视频显示成播放器，把 PDF 显示成原页，把脑图代码块显示成带连线的节点图。 */
export default function MdMediaPlugin(md) {
    const image = md.renderer.rules.image || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.image = (tokens, idx, options, env, self) => {
        const src = tokens[idx].attrGet('src') || ''
        const title = tokens[idx].content || tokens[idx].attrGet('alt') || ''
        if (VIDEO.test(src)) return renderVideoPlayer(src, title)
        if (PDF.test(src)) return renderPdfViewer(src, title)
        return image(tokens, idx, options, env, self)
    }

    const linkOpen = md.renderer.rules.link_open || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.link_open = (tokens, idx, options, env, self) => {
        const href = mediaHref(tokens[idx])
        if (VIDEO.test(href)) return renderVideoPlayer(href, linkText(tokens, idx) || tokens[idx].attrGet('title'))
        if (PDF.test(href)) return renderPdfViewer(href, linkText(tokens, idx) || tokens[idx].attrGet('title'))
        return linkOpen(tokens, idx, options, env, self)
    }

    const hideInsideMediaLink = (fallback) => (tokens, idx, options, env, self) => {
        for (let i = idx - 1; i >= 0; i--) {
            if (tokens[i].type === 'link_open') {
                const href = mediaHref(tokens[i])
                if (VIDEO.test(href) || PDF.test(href)) return ''
                break
            }
            if (tokens[i].type === 'link_close') break
        }
        return fallback(tokens, idx, options, env, self)
    }
    const text = md.renderer.rules.text || ((tokens, idx) => escapeHtml(tokens[idx].content))
    md.renderer.rules.text = hideInsideMediaLink(text)
    const linkClose = md.renderer.rules.link_close || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.link_close = hideInsideMediaLink(linkClose)

    const fence = md.renderer.rules.fence || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.fence = (tokens, idx, options, env, self) => {
        const token = tokens[idx]
        const outline = mindSource(token.info, token.content)
        if (outline != null) return renderMindmap(outline)
        return fence(tokens, idx, options, env, self)
    }
}
