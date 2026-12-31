// 海报全部在浏览器画布上绘制，不加载外部图片，也不上传任何内容。
const FONT = '"PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", "WenQuanYi Micro Hei", sans-serif'

export const THEMES = [
    {id: 'orange', name: '暖橙', from: '#ff9a3d', to: '#e8590c'},
    {id: 'blue', name: '海蓝', from: '#4c8dff', to: '#2b3fb8'},
    {id: 'green', name: '青绿', from: '#2fbf9b', to: '#0f766e'},
    {id: 'purple', name: '暮紫', from: '#9b6bff', to: '#5b2bb5'},
    {id: 'dark', name: '墨黑', from: '#3d4654', to: '#14181f'},
]

export const SIZES = {miniapp: [750, 1200], bootcamp: [750, 1200], course: [1280, 720], card: [750, 1100]}

const font = (ctx, size, weight = 400) => ctx.font = `${weight} ${size}px ${FONT}`

/** 按宽度折行，超出行数时以省略号结尾 */
export function wrap(ctx, text, width, maxLines) {
    const lines = []
    for (const para of String(text || '').split('\n')) {
        let line = ''
        for (const ch of para.match(/[A-Za-z0-9_.%+-]+|\s+|./gu) || []) {
            if (ctx.measureText(line + ch).width <= width) {
                line += ch
                continue
            }
            if (line) lines.push(line.trimEnd())
            line = ch.trimStart()
            while (ctx.measureText(line).width > width && line.length > 1) {
                let n = line.length - 1
                while (n > 1 && ctx.measureText(line.slice(0, n)).width > width) n--
                lines.push(line.slice(0, n))
                line = line.slice(n)
            }
        }
        if (line) lines.push(line)
    }
    if (lines.length <= maxLines) return lines
    const kept = lines.slice(0, maxLines)
    const last = Array.from(kept[maxLines - 1])
    while (last.length && ctx.measureText(last.join('') + '…').width > width) last.pop()
    kept[maxLines - 1] = last.join('') + '…'
    return kept
}

function text(ctx, str, x, y, {size, weight, color = '#fff', width, lines = 1, lh = 1.4, align = 'left'}) {
    font(ctx, size, weight)
    ctx.fillStyle = color
    ctx.textAlign = align
    ctx.textBaseline = 'top'
    const rows = wrap(ctx, str, width, lines)
    rows.forEach((r, i) => ctx.fillText(r, x, y + i * size * lh))
    return y + rows.length * size * lh
}

function box(ctx, x, y, w, h, r, fill) {
    ctx.beginPath()
    ctx.roundRect(x, y, w, h, r)
    ctx.fillStyle = fill
    ctx.fill()
}

function circle(ctx, x, y, r, fill) {
    ctx.beginPath()
    ctx.arc(x, y, r, 0, Math.PI * 2)
    ctx.fillStyle = fill
    ctx.fill()
}

function pill(ctx, str, x, y, size = 26) {
    if (!str) return
    font(ctx, size, 600)
    const label = wrap(ctx, str, 560, 1)[0]
    const w = ctx.measureText(label).width + size * 1.6
    box(ctx, x, y, w, size * 1.9, size, 'rgba(255,255,255,.22)')
    text(ctx, label, x + size * .8, y + size * .42, {size, weight: 600, width: 600})
}

function stats(ctx, items, x, y, w, color) {
    const step = w / items.length
    items.forEach(([value, label], i) => {
        const cx = x + step * (i + .5)
        text(ctx, String(value), cx, y, {size: 46, weight: 700, color, width: step - 10, align: 'center'})
        text(ctx, label, cx, y + 66, {size: 24, color: '#8492a6', width: step - 10, align: 'center'})
    })
}

function code(ctx, img, cx, cy, size, hint) {
    if (img) {
        const k = Math.min(size / img.width, size / img.height)
        ctx.drawImage(img, cx - img.width * k / 2, cy - img.height * k / 2, img.width * k, img.height * k)
        return
    }
    ctx.save()
    ctx.setLineDash([12, 10])
    ctx.strokeStyle = '#c0c4cc'
    ctx.lineWidth = 3
    ctx.beginPath()
    ctx.roundRect(cx - size / 2, cy - size / 2, size, size, 20)
    ctx.stroke()
    ctx.restore()
    text(ctx, hint, cx, cy - 14, {size: size > 200 ? 26 : 20, color: '#a8abb2', width: size - 20, align: 'center'})
}

const draw = {
    miniapp(ctx, d, t) {
        pill(ctx, d.tag, 60, 80)
        let y = text(ctx, d.title, 60, 170, {size: 64, weight: 700, width: 630, lines: 2, lh: 1.3})
        text(ctx, d.subtitle, 60, y + 24, {size: 32, width: 630, lines: 3, color: 'rgba(255,255,255,.9)', lh: 1.5})
        box(ctx, 60, 560, 630, 560, 32, '#fff')
        code(ctx, d.image, 375, 790, 340, '小程序码位置')
        text(ctx, d.footer, 375, 1000, {size: 32, weight: 600, color: t.to, width: 560, align: 'center'})
        text(ctx, d.brand, 375, 1056, {size: 24, color: '#8492a6', width: 560, align: 'center'})
    },
    bootcamp(ctx, d, t) {
        pill(ctx, d.tag, 60, 80)
        let y = text(ctx, d.title, 60, 170, {size: 62, weight: 700, width: 630, lines: 3, lh: 1.3})
        text(ctx, d.subtitle, 60, y + 24, {size: 30, width: 630, lines: 4, color: 'rgba(255,255,255,.9)', lh: 1.6})
        box(ctx, 60, 680, 630, 440, 32, '#fff')
        stats(ctx, d.stats, 80, 730, 590, t.to)
        box(ctx, 110, 870, 530, 2, 0, '#ebeef5')
        text(ctx, d.exam, 375, 905, {size: 32, weight: 600, color: '#303133', width: 560, align: 'center'})
        box(ctx, 130, 990, 490, 80, 40, t.to)
        text(ctx, d.footer, 375, 1013, {size: 30, weight: 600, width: 440, align: 'center'})
        text(ctx, d.brand, 375, 1148, {size: 22, color: 'rgba(255,255,255,.8)', width: 600, align: 'center'})
    },
    course(ctx, d, t) {
        // 右侧的书本图形
        ctx.save()
        ctx.translate(1040, 380)
        ctx.rotate(-0.12)
        box(ctx, -110, -150, 260, 340, 24, 'rgba(255,255,255,.25)')
        ctx.rotate(0.16)
        box(ctx, -150, -170, 260, 340, 24, '#fff')
        box(ctx, -110, -120, 150, 22, 11, t.to)
        ;[-60, -20, 20].forEach((o, i) => box(ctx, -110, o, 180 - i * 40, 14, 7, '#e4e7ed'))
        circle(ctx, 50, 110, 26, t.from)
        ctx.restore()
        pill(ctx, d.tag, 90, 110, 28)
        let y = text(ctx, d.title, 90, 210, {size: 72, weight: 700, width: 740, lines: 2, lh: 1.3})
        text(ctx, d.subtitle, 90, y + 24, {size: 34, width: 720, lines: 2, color: 'rgba(255,255,255,.9)', lh: 1.5})
        text(ctx, d.footer, 90, 610, {size: 28, color: 'rgba(255,255,255,.85)', width: 720})
    },
    card(ctx, d, t) {
        text(ctx, d.brand, 375, 80, {size: 28, color: 'rgba(255,255,255,.9)', width: 600, align: 'center'})
        box(ctx, 60, 260, 630, 760, 36, '#fff')
        circle(ctx, 375, 260, 110, '#fff')
        circle(ctx, 375, 260, 98, t.to)
        const avatar = Array.from(d.avatar || d.title || '?').slice(0, 4).join('')
        const size = [0, 80, 60, 44, 36][Array.from(avatar).length]
        ctx.save()
        font(ctx, size, 700)
        ctx.fillStyle = '#fff'
        ctx.textAlign = 'center'
        ctx.textBaseline = 'middle'
        ctx.fillText(avatar, 375, 262)
        ctx.restore()
        text(ctx, d.title, 375, 400, {size: 52, weight: 700, color: '#1f2d3d', width: 560, align: 'center'})
        text(ctx, d.tag, 375, 480, {size: 28, weight: 600, color: t.to, width: 560, align: 'center'})
        text(ctx, d.subtitle, 375, 550, {size: 30, color: '#606266', width: 520, lines: 3, lh: 1.6, align: 'center'})
        if (d.stats.length) {
            box(ctx, 100, 740, 550, 150, 20, '#f7f8fa')
            stats(ctx, d.stats, 100, 765, 550, t.to)
        }
        text(ctx, d.footer, 375, 940, {size: 24, color: '#8492a6', width: 560, align: 'center'})
    },
}

export function renderPoster(canvas, type, themeId, data) {
    const [w, h] = SIZES[type]
    const t = THEMES.find(x => x.id === themeId) || THEMES[0]
    canvas.width = w
    canvas.height = h
    const ctx = canvas.getContext('2d')
    const g = ctx.createLinearGradient(0, 0, w, h)
    g.addColorStop(0, t.from)
    g.addColorStop(1, t.to)
    ctx.fillStyle = g
    ctx.fillRect(0, 0, w, h)
    circle(ctx, w * .95, h * .08, Math.min(w, h) * .38, 'rgba(255,255,255,.10)')
    circle(ctx, w * .02, h * .92, Math.min(w, h) * .3, 'rgba(255,255,255,.08)')
    draw[type](ctx, data, t)
}
