package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.poi.hwpf.HWPFDocument;
import org.apache.poi.hwpf.extractor.WordExtractor;
import org.apache.poi.xwpf.usermodel.IBodyElement;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;
import org.apache.poi.xwpf.usermodel.XWPFTable;
import org.apache.poi.xwpf.usermodel.XWPFTableCell;
import org.apache.poi.xwpf.usermodel.XWPFTableRow;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * 把上传的 PDF、Word、TXT 和 Markdown 转成文章正文用的 Markdown。
 * PDF 用 PDFBox 抽取文本；.doc 用 POI HWPF；.docx 用 POI XWPF 保留标题、列表和表格。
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
                case PDF -> fromPlain(pdfText(data));
                case DOC -> fromPlain(docText(data));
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

    private static String pdfText(byte[] data) throws IOException {
        try (PDDocument doc = Loader.loadPDF(data)) {
            PDFTextStripper stripper = new PDFTextStripper();
            stripper.setSortByPosition(true);
            return stripper.getText(doc);
        }
    }

    private static String docText(byte[] data) throws IOException {
        try (HWPFDocument doc = new HWPFDocument(new ByteArrayInputStream(data));
             WordExtractor extractor = new WordExtractor(doc)) {
            return extractor.getText();
        }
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
        String[] parts = normalized.split("\n{2,}");
        StringBuilder out = new StringBuilder();
        for (String part : parts) {
            String text = part.strip().replaceAll("[ \t]+\n", "\n");
            if (!text.isEmpty()) {
                block(out, text);
            }
        }
        return out.toString().strip();
    }

    private static String text(byte[] data) {
        return new String(data, StandardCharsets.UTF_8);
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
