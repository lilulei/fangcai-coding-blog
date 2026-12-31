const clock = (sec) => {
    if (!Number.isFinite(sec) || sec < 0) return '0:00'
    const m = Math.floor(sec / 60)
    const s = Math.floor(sec % 60)
    return `${m}:${String(s).padStart(2, '0')}`
}

const pageBase = (src) => String(src || '').replace(/[?#].*$/, '')

const bindPlayer = (player) => {
    if (player.dataset.ready === '1') return
    const video = player.querySelector('video')
    const play = player.querySelector('[data-act="play"]')
    const mute = player.querySelector('[data-act="mute"]')
    const full = player.querySelector('[data-act="full"]')
    const seek = player.querySelector('.md-player-seek')
    const time = player.querySelector('.md-player-time')
    if (!video || !play || !seek || !time) return
    player.dataset.ready = '1'

    const sync = () => {
        play.textContent = video.paused ? '播放' : '暂停'
        if (mute) mute.textContent = video.muted || video.volume === 0 ? '取消静音' : '静音'
        const duration = video.duration || 0
        time.textContent = `${clock(video.currentTime)} / ${clock(duration)}`
        if (duration > 0) seek.value = String(Math.round(video.currentTime / duration * 1000))
    }

    play.addEventListener('click', () => {
        if (video.paused) video.play().catch(() => {})
        else video.pause()
    })
    video.addEventListener('click', () => play.click())
    video.addEventListener('play', sync)
    video.addEventListener('pause', sync)
    video.addEventListener('timeupdate', sync)
    video.addEventListener('loadedmetadata', sync)
    video.addEventListener('ended', sync)
    seek.addEventListener('input', () => {
        if (!video.duration) return
        video.currentTime = Number(seek.value) / 1000 * video.duration
        sync()
    })
    mute?.addEventListener('click', () => {
        video.muted = !video.muted
        sync()
    })
    full?.addEventListener('click', () => {
        const node = player.requestFullscreen ? player : video
        if (document.fullscreenElement) document.exitFullscreen?.()
        else node.requestFullscreen?.()
    })
    sync()
}

const mountPdf = async (box) => {
    if (box.dataset.ready === '1' || box.dataset.loading === '1') return
    const src = box.getAttribute('data-src')
    const pages = box.querySelector('.md-pdf-pages')
    if (!src || !pages) return
    box.dataset.loading = '1'
    try {
        const metaRes = await fetch(`${pageBase(src)}/pages`)
        if (!metaRes.ok) throw new Error('无法读取 PDF 页数')
        const meta = await metaRes.json()
        const total = Number(meta.pages || meta.data?.pages || 0)
        if (!total) throw new Error('PDF 没有可展示的页面')
        pages.innerHTML = ''
        for (let i = 1; i <= total; i++) {
            const img = document.createElement('img')
            img.className = 'md-pdf-page'
            img.alt = `第 ${i} 页`
            img.loading = i === 1 ? 'eager' : 'lazy'
            img.src = `${pageBase(src)}/pages/${i}`
            pages.appendChild(img)
        }
        box.dataset.ready = '1'
    } catch (err) {
        pages.innerHTML = `<p class="md-pdf-status">${err.message || '原 PDF 暂时无法显示'}</p>`
    } finally {
        delete box.dataset.loading
    }
}

const unwrapFigure = (node) => {
    const figure = node.closest?.('figure')
    if (figure && figure.contains(node) && figure.childElementCount === 1) {
        figure.replaceWith(node)
    }
}

/** 预览 HTML 插入后再接上播放控件，并把 PDF 占位换成原页图片。 */
export function enhanceMdMedia(root = document) {
    root.querySelectorAll?.('.md-player').forEach((player) => {
        unwrapFigure(player)
        bindPlayer(player)
    })
    root.querySelectorAll?.('.md-pdf').forEach((box) => {
        unwrapFigure(box)
        mountPdf(box)
    })
}
