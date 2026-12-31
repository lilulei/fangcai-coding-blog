package cn.fangcai.blog.uitls;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.apache.pdfbox.text.PDFTextStripper;

import java.awt.image.BufferedImage;
import java.io.IOException;

/**
 * 把 PDF 转成可读的 Markdown。有文字层时按页抽取；
 * 页面几乎抽不出汉字时，渲染页面再识别文字。
 */
final class PdfMarkdown {

    private PdfMarkdown() {
    }

    static String convert(byte[] data) throws IOException {
        StringBuilder out = new StringBuilder();
        try (PDDocument doc = Loader.loadPDF(data)) {
            PDFRenderer renderer = new PDFRenderer(doc);
            for (int i = 1; i <= doc.getNumberOfPages(); i++) {
                String text = pageText(doc, i);
                if (!hasUsableText(text)) {
                    BufferedImage image = renderer.renderImageWithDPI(i - 1, 320);
                    String ocr = ocrPage(image);
                    if (PageOcr.cjkCount(ocr) > PageOcr.cjkCount(text)
                            || ocr.replaceAll("\\s+", "").length() > text.replaceAll("\\s+", "").length() + 20) {
                        text = ocr;
                    }
                }
                String pageMd = collapseOutline(toMarkdown(text));
                if (!pageMd.isBlank()) {
                    if (!out.isEmpty()) {
                        out.append("\n\n");
                    }
                    out.append(pageMd);
                }
            }
        }
        return out.toString().strip();
    }

    private static boolean hasUsableText(String text) {
        if (text == null || text.isBlank()) {
            return false;
        }
        int cjk = PageOcr.cjkCount(text);
        if (cjk >= 20) {
            return true;
        }
        return looksLikeLatinProse(text);
    }

    private static boolean looksLikeLatinProse(String text) {
        if (PageOcr.cjkCount(text) > 0 || text.contains("---")) {
            return false;
        }
        String compact = text.replaceAll("\\s+", "");
        int ascii = 0;
        for (int i = 0; i < compact.length(); i++) {
            char ch = compact.charAt(i);
            if ((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z')) {
                ascii++;
            }
        }
        if (ascii < 8 || ascii * 2 < compact.length()) {
            return false;
        }
        int words = 0;
        int letters = 0;
        for (String token : text.split("[^A-Za-z]+")) {
            if (token.length() >= 3) {
                words++;
                letters += token.length();
            }
        }
        return words >= 2 && letters >= 8;
    }

    private static String pageText(PDDocument doc, int pageNo) throws IOException {
        PDFTextStripper stripper = new PDFTextStripper();
        stripper.setSortByPosition(true);
        stripper.setStartPage(pageNo);
        stripper.setEndPage(pageNo);
        return PageOcr.compactLines(stripper.getText(doc));
    }

    private static String ocrPage(BufferedImage image) {
        StringBuilder out = new StringBuilder();
        for (BufferedImage slide : splitSlides(image)) {
            String text = PageOcr.read(cropDarkLeft(slide));
            if (text == null || text.isBlank()) {
                continue;
            }
            if (!out.isEmpty()) {
                out.append("\n\n");
            }
            out.append(text.strip());
        }
        return out.toString();
    }

    private static BufferedImage[] splitSlides(BufferedImage image) {
        int w = image.getWidth();
        int h = image.getHeight();
        if (h < w * 1.35) {
            return new BufferedImage[]{image};
        }
        int from = h * 42 / 100;
        int to = h * 58 / 100;
        int split = h / 2;
        int best = -1;
        for (int y = from; y <= to; y++) {
            int light = 0;
            for (int x = w / 8; x < w * 7 / 8; x += 6) {
                int rgb = image.getRGB(x, y);
                int r = (rgb >> 16) & 0xff;
                int g = (rgb >> 8) & 0xff;
                int b = rgb & 0xff;
                if (r + g + b > 700) {
                    light++;
                }
            }
            if (light > best) {
                best = light;
                split = y;
            }
        }
        if (split < 40 || h - split < 40) {
            return new BufferedImage[]{image};
        }
        return new BufferedImage[]{
                image.getSubimage(0, 0, w, split),
                image.getSubimage(0, split, w, h - split)
        };
    }

    static String toMarkdown(String raw) {
        if (raw == null || raw.isBlank()) {
            return "";
        }
        String[] lines = raw.replace("\r\n", "\n").replace('\r', '\n').split("\n");
        StringBuilder out = new StringBuilder();
        StringBuilder pending = new StringBuilder();
        boolean pendingList = false;
        boolean sectionStart = true;
        boolean lastHeading = false;
        for (String rawLine : lines) {
            String text = cleanLine(PageOcr.compactCjk(rawLine));
            if (text.isEmpty() || skip(text)) {
                flush(out, pending, pendingList);
                pendingList = false;
                sectionStart = true;
                lastHeading = false;
                continue;
            }
            if (isHeading(text, sectionStart || lastHeading)) {
                flush(out, pending, pendingList);
                pendingList = false;
                sectionStart = false;
                lastHeading = true;
                block(out, headingMark(text) + " " + stripBullet(text));
                continue;
            }
            sectionStart = false;
            lastHeading = false;
            if (isList(text)) {
                flush(out, pending, pendingList);
                pending.append(listText(text));
                pendingList = true;
                continue;
            }
            if (pendingList) {
                if (isList(text) || isOption(text) || text.contains(" | ")
                        || pending.toString().endsWith("。") || pending.toString().endsWith("：")) {
                    flush(out, pending, true);
                    pendingList = false;
                } else {
                    pending.append(text);
                    continue;
                }
            }
            if (isList(text)) {
                flush(out, pending, pendingList);
                pending.append(listText(text));
                pendingList = true;
                continue;
            }
            if (pending.isEmpty()) {
                pending.append(text);
                continue;
            }
            if (isOption(text) || isHeading(text, false) || text.contains(" | ") || pending.toString().contains(" | ")) {
                flush(out, pending, false);
                pending.append(text);
            } else if (shouldJoin(pending.toString(), text)) {
                pending.append(text);
            } else {
                flush(out, pending, false);
                pending.append(text);
            }
        }
        flush(out, pending, pendingList);
        return out.toString().strip();
    }

    private static boolean shouldJoin(String pending, String next) {
        if (pending.endsWith("。") || pending.endsWith("！") || pending.endsWith("？")
                || pending.endsWith("；") || pending.endsWith("：") || pending.endsWith(":")
                || pending.contains(" | ") || next.contains(" | ")) {
            return false;
        }
        return pending.length() >= 16;
    }

    private static boolean isHeading(String text, boolean sectionStart) {
        String plain = stripBullet(text);
        if (plain.length() < 2 || plain.length() > 18 || plain.contains(" | ")) {
            return false;
        }
        if (plain.matches(".*[，。；：、？！,.;:].*") || isOption(plain)) {
            return false;
        }
        if (plain.matches(".*\\d{2,}.*")) {
            return false;
        }
        if (plain.matches("^[（(][0-9一二三四五六七八九十]+[)）].{1,14}$")) {
            return true;
        }
        return sectionStart && plain.length() <= 14;
    }

    private static boolean isOption(String text) {
        return text.matches("^[A-Da-d][\\.、．].+") || text.matches("^[【〖\\[]?答案[】〗\\]]?[:：]?.*");
    }

    private static String headingMark(String text) {
        String plain = stripBullet(text);
        return plain.length() <= 12 ? "##" : "###";
    }

    private static boolean isList(String text) {
        return text.matches("^[◆♦●•·▪▫►▶※*令√✓镶]\\s*.+")
                || text.matches("^[0Oo合分]\\s*[\\u4e00-\\u9fff].+")
                || text.matches("^[“\"「『]\\s*.+")
                || text.matches("^[/／]\\s*.+")
                || text.matches("^[-*]\\s+.+")
                || text.matches("^[（(]?[0-9]+[)）、.].+");
    }

    private static String listText(String text) {
        String plain = stripBullet(text);
        if (plain.matches("^[（(]?[0-9]+[)）、.].+")) {
            return plain.replaceFirst("^[（(]?([0-9]+)[)）、.]\\s*", "$1. ");
        }
        return "- " + plain;
    }

    private static String stripBullet(String text) {
        return text.replaceFirst("^[◆♦●•·▪▫►▶※*令√✓镶/／\\-]+\\s*", "")
                .replaceFirst("^[0Oo合分]\\s*(?=[\\u4e00-\\u9fff])", "")
                .replaceFirst("^[“\"「『]\\s*", "")
                .strip();
    }

    private static String cleanLine(String text) {
        if (text == null) {
            return "";
        }
        String cleaned = text.replace("文老师软考教育", "").replaceAll("\\s*\\|\\s*$", "").strip();
        if (cleaned.startsWith("急") && cleaned.length() > 2 && PageOcr.isCjk(cleaned.charAt(1))) {
            cleaned = "◆" + cleaned.substring(1);
        }
        return cleaned;
    }

    private static void flush(StringBuilder out, StringBuilder pending, boolean list) {
        if (pending.isEmpty()) {
            return;
        }
        String text = pending.toString().strip();
        pending.setLength(0);
        if (text.isEmpty()) {
            return;
        }
        if (list && !text.startsWith("- ") && !text.matches("^[0-9]+\\. .*")) {
            text = "- " + text;
        }
        block(out, text);
    }

    private static void block(StringBuilder out, String text) {
        if (!out.isEmpty()) {
            out.append("\n\n");
        }
        out.append(text);
    }

    private static boolean skip(String text) {
        String compact = text.replace(" ", "");
        return compact.equals("文老师软考教育")
                || compact.contains("软考领导者")
                || compact.contains("联合开发")
                || compact.equals("希赛")
                || compact.equals("谢谢！")
                || compact.equals("谢谢!")
                || compact.equals("谢谢，")
                || compact.equals("谢谢")
                || compact.equals("本")
                || compact.matches("^[0-9]{1,3}$")
                || compact.matches("^[0-9]{1,2}\\s*[0-9]\\.[0-9]$")
                || compact.matches("^[A-Za-z]{1,3}$")
                || looksLikeOcrJunk(compact);
    }

    private static boolean looksLikeOcrJunk(String compact) {
        int cjk = PageOcr.cjkCount(compact);
        int latin = 0;
        for (int i = 0; i < compact.length(); i++) {
            char ch = compact.charAt(i);
            if ((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z')) {
                latin++;
            }
        }
        return compact.length() <= 16 && cjk > 0 && latin >= 2 && cjk <= 4 && !compact.contains("ISO")
                && !compact.contains("GB") && !compact.contains("IEC");
    }

    /** 封面或目录页常被拆成一串空标题，收成一个标题加列表。 */
    static String collapseOutline(String pageMd) {
        if (pageMd == null || pageMd.isBlank()) {
            return "";
        }
        String[] blocks = pageMd.split("\n\n");
        int headings = 0;
        int others = 0;
        for (String block : blocks) {
            if (block.isBlank()) {
                continue;
            }
            if (block.startsWith("#")) {
                headings++;
            } else {
                others++;
            }
        }
        if (headings < 3 || others > 0) {
            return pageMd;
        }
        StringBuilder out = new StringBuilder();
        boolean first = true;
        for (String block : blocks) {
            if (block.isBlank()) {
                continue;
            }
            String title = block.replaceFirst("^#+\\s*", "").strip();
            if (title.isEmpty()) {
                continue;
            }
            if (first) {
                block(out, "## " + title);
                first = false;
            } else {
                block(out, "- " + title);
            }
        }
        return out.toString().strip();
    }

    private static BufferedImage cropDarkLeft(BufferedImage image) {
        int w = image.getWidth();
        int h = image.getHeight();
        int midDark = 0;
        int midTotal = 0;
        int sampleX = Math.max(6, w / 40);
        for (int y = h * 2 / 5; y < h * 7 / 10; y += 6) {
            int rgb = image.getRGB(sampleX, y);
            int sum = ((rgb >> 16) & 0xff) + ((rgb >> 8) & 0xff) + (rgb & 0xff);
            if (sum < 280) {
                midDark++;
            }
            midTotal++;
        }
        if (midTotal == 0 || midDark * 1.0 / midTotal < 0.55) {
            return image;
        }
        int cut = 0;
        for (int x = 0; x < w / 3; x++) {
            int dark = 0;
            int total = 0;
            for (int y = h * 2 / 5; y < h * 7 / 10; y += 4) {
                int rgb = image.getRGB(x, y);
                int sum = ((rgb >> 16) & 0xff) + ((rgb >> 8) & 0xff) + (rgb & 0xff);
                if (sum < 320) {
                    dark++;
                }
                total++;
            }
            if (total > 0 && dark * 1.0 / total > 0.4) {
                cut = x + 6;
            } else if (cut > 0 && x > cut + 10) {
                break;
            }
        }
        if (cut < 24 || cut > w / 3) {
            return image;
        }
        return image.getSubimage(cut, 0, w - cut, h);
    }
}
