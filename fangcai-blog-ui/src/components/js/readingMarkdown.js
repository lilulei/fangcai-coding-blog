const PDF_DOC = /!\[[^\]]*]\([^)]+\.pdf(?:[?#][^)]*)?\)|\[[^\]]*]\([^)]+\.pdf(?:[?#][^)]*)?\)/i
const KEEP = /```(?:mindmap|脑图|思维导图)[\s\S]*?```|!\[[^\]]*]\([^)]+\)|\[[^\]]*]\([^)]+\.(?:pdf|mp4|webm|ogg)(?:[?#][^)]*)?\)/gi

/** 正文里有原 PDF 时，阅读页只留下视频、图片、脑图和 PDF 原页，识别文字稿不带到前台。 */
export function readingMarkdown(md) {
    const source = String(md || '')
    if (!PDF_DOC.test(source)) return source
    const kept = source.match(KEEP) || []
    return kept.join('\n\n')
}
