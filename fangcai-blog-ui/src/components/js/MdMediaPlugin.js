const VIDEO = /\.(mp4|webm|ogg)(?:$|[?#])/i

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

/** 阅读页把 mp4 等视频链接显示成播放器，把脑图代码块显示成带连线的节点图。 */
export default function MdMediaPlugin(md) {
    const image = md.renderer.rules.image || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.image = (tokens, idx, options, env, self) => {
        const src = tokens[idx].attrGet('src') || ''
        if (VIDEO.test(src)) {
            const title = tokens[idx].content || tokens[idx].attrGet('alt') || '视频'
            return `<video class="md-video" data-test="md-video" controls preload="metadata" src="${escapeHtml(src)}" title="${escapeHtml(title)}"></video>`
        }
        return image(tokens, idx, options, env, self)
    }

    const fence = md.renderer.rules.fence || ((tokens, idx, options, env, self) => self.renderToken(tokens, idx, options))
    md.renderer.rules.fence = (tokens, idx, options, env, self) => {
        const token = tokens[idx]
        const outline = mindSource(token.info, token.content)
        if (outline != null) return renderMindmap(outline)
        return fence(tokens, idx, options, env, self)
    }
}
