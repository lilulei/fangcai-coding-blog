package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import org.apache.poi.hwpf.HWPFDocument;
import org.apache.poi.hwpf.usermodel.Paragraph;
import org.apache.poi.hwpf.usermodel.Range;
import org.apache.poi.xwpf.usermodel.IBodyElement;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;
import org.apache.poi.xwpf.usermodel.XWPFTable;
import org.apache.poi.xwpf.usermodel.XWPFTableCell;
import org.apache.poi.xwpf.usermodel.XWPFTableRow;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.Charset;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * 把上传的 PDF、Word、TXT 和 Markdown 转成文章正文用的 Markdown。
 * PDF 按版面抽取，必要时识别页面文字；.doc 按段落保留标题和列表；.docx 保留标题、列表和表格。
 */
public final class DocumentMarkdown {

    private DocumentMarkdown() {
    }

    public static String convert(MediaStorage.Kind kind, byte[] data) {
        if (kind == null || !kind.isDocument()) {
            throw bad("只能把 PDF、Word、TXT 或 Markdown 转成正文");
        }
        try {
            String markdown = switch (kind) {
                case PDF -> PdfMarkdown.convert(data);
                case DOC -> fromDoc(data);
                case DOCX -> fromDocx(data);
                case TXT -> fromPlain(text(data));
                case MD -> text(data).strip();
                default -> throw bad("只能把 PDF、Word、TXT 或 Markdown 转成正文");
            };
            if (markdown.isBlank()) {
                throw bad("文档里没有可转换的文字");
            }
            return markdown;
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw bad("文档转换失败");
        }
    }

    private static String fromDoc(byte[] data) throws IOException {
        StringBuilder out = new StringBuilder();
        try (HWPFDocument doc = new HWPFDocument(new ByteArrayInputStream(data))) {
            Range range = doc.getRange();
            for (int i = 0; i < range.numParagraphs(); i++) {
                Paragraph paragraph = range.getParagraph(i);
                String text = paragraph.text() == null ? "" : paragraph.text().replace("\u0007", "").strip();
                if (text.isEmpty()) {
                    continue;
                }
                int style = paragraph.getStyleIndex();
                if (style >= 1 && style <= 6) {
                    block(out, "#".repeat(style) + " " + text);
                    continue;
                }
                if (paragraph.isInList()) {
                    block(out, "- " + text);
                    continue;
                }
                block(out, text);
            }
        }
        return out.toString().strip();
    }

    private static String fromDocx(byte[] data) throws IOException {
        StringBuilder out = new StringBuilder();
        try (XWPFDocument doc = new XWPFDocument(new ByteArrayInputStream(data))) {
            for (IBodyElement element : doc.getBodyElements()) {
                if (element instanceof XWPFParagraph paragraph) {
                    appendParagraph(out, paragraph);
                } else if (element instanceof XWPFTable table) {
                    appendTable(out, table);
                }
            }
        }
        return out.toString().strip();
    }

    private static void appendParagraph(StringBuilder out, XWPFParagraph paragraph) {
        String text = paragraph.getText() == null ? "" : paragraph.getText().strip();
        if (text.isEmpty()) {
            return;
        }
        String style = paragraph.getStyle() == null ? "" : paragraph.getStyle().toLowerCase(Locale.ROOT);
        if (style.contains("heading") || style.contains("标题")) {
            int level = 2;
            for (int i = 1; i <= 6; i++) {
                if (style.contains(String.valueOf(i))) {
                    level = i;
                    break;
                }
            }
            block(out, "#".repeat(level) + " " + text);
            return;
        }
        if (paragraph.getNumID() != null) {
            block(out, "- " + text);
            return;
        }
        block(out, text);
    }

    private static void appendTable(StringBuilder out, XWPFTable table) {
        List<XWPFTableRow> rows = table.getRows();
        if (rows.isEmpty()) {
            return;
        }
        List<String> lines = new ArrayList<>();
        int cols = 0;
        for (int r = 0; r < rows.size(); r++) {
            List<XWPFTableCell> cells = rows.get(r).getTableCells();
            cols = Math.max(cols, cells.size());
            StringBuilder line = new StringBuilder("|");
            for (XWPFTableCell cell : cells) {
                line.append(' ').append(cell.getText().replace('\n', ' ').strip()).append(" |");
            }
            lines.add(line.toString());
            if (r == 0) {
                StringBuilder sep = new StringBuilder("|");
                for (int i = 0; i < cells.size(); i++) {
                    sep.append(" --- |");
                }
                lines.add(sep.toString());
            }
        }
        if (cols == 0) {
            return;
        }
        block(out, String.join("\n", lines));
    }

    static String fromPlain(String raw) {
        if (raw == null) {
            return "";
        }
        String normalized = raw.replace("\r\n", "\n").replace('\r', '\n');
        String[] lines = normalized.split("\n");
        StringBuilder out = new StringBuilder();
        StringBuilder para = new StringBuilder();
        for (String line : lines) {
            String text = line.strip();
            if (text.isEmpty()) {
                flushPlain(out, para);
                continue;
            }
            if (text.startsWith("#") || text.matches("^[-*+]\\s+.+") || text.matches("^[0-9]+[\\.、]\\s*.+")
                    || text.matches("^[◆♦●•].+")) {
                flushPlain(out, para);
                if (text.matches("^[◆♦●•].+")) {
                    block(out, "- " + text.substring(1).strip());
                } else if (text.matches("^[0-9]+[、]\\s*.+")) {
                    block(out, text.replaceFirst("^([0-9]+)[、]\\s*", "$1. "));
                } else {
                    block(out, text);
                }
                continue;
            }
            if (!para.isEmpty()) {
                para.append('\n');
            }
            para.append(text);
        }
        flushPlain(out, para);
        return out.toString().strip();
    }

    private static void flushPlain(StringBuilder out, StringBuilder para) {
        if (para.isEmpty()) {
            return;
        }
        block(out, para.toString().strip());
        para.setLength(0);
    }

    private static String text(byte[] data) {
        if (data.length >= 3 && (data[0] & 0xff) == 0xEF && (data[1] & 0xff) == 0xBB && (data[2] & 0xff) == 0xBF) {
            return new String(data, 3, data.length - 3, StandardCharsets.UTF_8);
        }
        try {
            return StandardCharsets.UTF_8.newDecoder()
                    .onMalformedInput(CodingErrorAction.REPORT)
                    .onUnmappableCharacter(CodingErrorAction.REPORT)
                    .decode(ByteBuffer.wrap(data))
                    .toString();
        } catch (CharacterCodingException e) {
            return new String(data, Charset.forName("GBK"));
        }
    }

    private static void block(StringBuilder out, String text) {
        if (!out.isEmpty()) {
            out.append("\n\n");
        }
        out.append(text);
    }

    private static FcBusinessException bad(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }
}
