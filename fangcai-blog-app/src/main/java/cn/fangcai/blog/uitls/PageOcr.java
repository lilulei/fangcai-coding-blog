package cn.fangcai.blog.uitls;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.TimeUnit;

/**
 * 识别扫描页或图片型 PDF 页面上的文字，按阅读顺序返回各行。
 */
final class PageOcr {

    private PageOcr() {
    }

    static String read(BufferedImage image) {
        Path dir = null;
        try {
            dir = Files.createTempDirectory("fangcai-ocr-");
            Path png = dir.resolve("page.png");
            ImageIO.write(image, "png", png.toFile());
            String win = windows(png, dir);
            if (cjkCount(win) >= 20) {
                return win;
            }
            String tess = tesseract(png, dir);
            return cjkCount(tess) > cjkCount(win) ? tess : win;
        } catch (Exception e) {
            return "";
        } finally {
            deleteTree(dir);
        }
    }

    private static String tesseract(Path png, Path dir) throws IOException, InterruptedException {
        Path exe = findTesseract();
        Path tessdata = findTessdata();
        if (exe == null || tessdata == null) {
            return "";
        }
        Path outBase = dir.resolve("tess");
        ProcessBuilder pb = new ProcessBuilder(
                exe.toString(), png.toString(), outBase.toString(),
                "-l", "chi_sim", "--psm", "4", "--oem", "1");
        pb.environment().put("TESSDATA_PREFIX", tessdata.toString());
        pb.redirectErrorStream(true);
        Process process = pb.start();
        drain(process.getInputStream());
        if (!process.waitFor(90, TimeUnit.SECONDS)) {
            process.destroyForcibly();
            return "";
        }
        Path txt = dir.resolve("tess.txt");
        if (!Files.isRegularFile(txt)) {
            return "";
        }
        return compactLines(Files.readString(txt, StandardCharsets.UTF_8));
    }

    private static String windows(Path png, Path dir) throws IOException, InterruptedException {
        if (!isWindows()) {
            return "";
        }
        Path script = dir.resolve("win-ocr-lines.ps1");
        try (InputStream in = PageOcr.class.getResourceAsStream("/ocr/win-ocr-lines.ps1")) {
            if (in == null) {
                return "";
            }
            Files.copy(in, script);
        }
        Path out = dir.resolve("win.txt");
        ProcessBuilder pb = new ProcessBuilder(
                "powershell", "-NoProfile", "-ExecutionPolicy", "Bypass",
                "-File", script.toString(),
                "-ImagePath", png.toAbsolutePath().toString(),
                "-OutPath", out.toAbsolutePath().toString());
        pb.redirectErrorStream(true);
        Process process = pb.start();
        drain(process.getInputStream());
        if (!process.waitFor(90, TimeUnit.SECONDS)) {
            process.destroyForcibly();
            return "";
        }
        if (!Files.isRegularFile(out)) {
            return "";
        }
        List<WinLine> lines = new ArrayList<>();
        for (String raw : Files.readAllLines(out, StandardCharsets.UTF_8)) {
            int bar = raw.indexOf('|');
            if (bar <= 0) {
                continue;
            }
            String[] box = raw.substring(0, bar).split(",");
            if (box.length < 4) {
                continue;
            }
            String text = compactCjk(raw.substring(bar + 1));
            if (!text.isEmpty()) {
                lines.add(new WinLine(parse(box[0]), parse(box[1]), parse(box[2]), parse(box[3]), text));
            }
        }
        return layout(lines);
    }

    static String layout(List<WinLine> lines) {
        if (lines.isEmpty()) {
            return "";
        }
        lines.sort(Comparator.comparingDouble(WinLine::y).thenComparingDouble(WinLine::x));
        List<List<WinLine>> rows = new ArrayList<>();
        for (WinLine line : lines) {
            List<WinLine> row = rows.isEmpty() ? null : rows.get(rows.size() - 1);
            if (row != null && sameRow(row.get(0), line)) {
                row.add(line);
            } else {
                row = new ArrayList<>();
                row.add(line);
                rows.add(row);
            }
        }
        StringBuilder text = new StringBuilder();
        for (List<WinLine> row : rows) {
            row.sort(Comparator.comparingDouble(WinLine::x));
            StringBuilder line = new StringBuilder();
            WinLine prev = null;
            for (WinLine item : row) {
                if (prev != null) {
                    double gap = item.x - (prev.x + prev.w);
                    line.append(gap > Math.max(28, prev.h * 1.2) ? " | " : "");
                }
                line.append(item.text);
                prev = item;
            }
            String joined = compactCjk(line.toString());
            if (joined.isEmpty()) {
                continue;
            }
            if (!text.isEmpty()) {
                text.append('\n');
            }
            text.append(joined);
        }
        return text.toString();
    }

    private static boolean sameRow(WinLine a, WinLine b) {
        double overlap = Math.min(a.y + a.h, b.y + b.h) - Math.max(a.y, b.y);
        double minH = Math.max(8, Math.min(a.h, b.h));
        return overlap >= minH * 0.45 || Math.abs(a.y - b.y) <= Math.max(10, minH * 0.55);
    }

    static String compactLines(String raw) {
        if (raw == null) {
            return "";
        }
        StringBuilder out = new StringBuilder();
        for (String line : raw.replace("\r\n", "\n").replace('\r', '\n').split("\n")) {
            String text = compactCjk(line);
            if (text.isEmpty()) {
                if (!out.isEmpty() && out.charAt(out.length() - 1) != '\n') {
                    out.append('\n');
                }
                continue;
            }
            if (!out.isEmpty()) {
                out.append('\n');
            }
            out.append(text);
        }
        return out.toString().strip();
    }

    static String compactCjk(String text) {
        if (text == null || text.isEmpty()) {
            return "";
        }
        StringBuilder out = new StringBuilder();
        String src = text.replace('\u00a0', ' ').replace('\u3000', ' ').strip();
        for (int i = 0; i < src.length(); i++) {
            char ch = src.charAt(i);
            if (ch == ' ' && i > 0 && i + 1 < src.length() && isCjk(src.charAt(i - 1)) && isCjkOrPunct(src.charAt(i + 1))) {
                continue;
            }
            if (ch == ' ' && i > 0 && i + 1 < src.length() && isCjkOrPunct(src.charAt(i - 1)) && isCjk(src.charAt(i + 1))) {
                continue;
            }
            out.append(ch);
        }
        return out.toString().replaceAll("[ \\t]*\\|[ \\t]*", " | ").replaceAll("[ \\t]{2,}", " ").strip();
    }

    static boolean isCjk(char ch) {
        return ch >= 0x4E00 && ch <= 0x9FFF;
    }

    private static boolean isCjkOrPunct(char ch) {
        return isCjk(ch) || "，。；：、？！《》【】（）()".indexOf(ch) >= 0;
    }

    static int cjkCount(String text) {
        if (text == null) {
            return 0;
        }
        int n = 0;
        for (int i = 0; i < text.length(); i++) {
            if (isCjk(text.charAt(i))) {
                n++;
            }
        }
        return n;
    }

    private static Path findTesseract() {
        List<Path> candidates = new ArrayList<>();
        String path = System.getenv("PATH");
        if (path != null) {
            for (String dir : path.split(isWindows() ? ";" : ":")) {
                if (!dir.isBlank()) {
                    candidates.add(Path.of(dir, isWindows() ? "tesseract.exe" : "tesseract"));
                }
            }
        }
        candidates.add(Path.of("C:\\Program Files\\Tesseract-OCR\\tesseract.exe"));
        candidates.add(Path.of("C:\\Program Files (x86)\\Tesseract-OCR\\tesseract.exe"));
        candidates.add(Path.of("/usr/bin/tesseract"));
        candidates.add(Path.of("/usr/local/bin/tesseract"));
        for (Path candidate : candidates) {
            if (Files.isRegularFile(candidate)) {
                return candidate;
            }
        }
        return null;
    }

    private static Path findTessdata() {
        List<Path> candidates = new ArrayList<>();
        String prefix = System.getenv("TESSDATA_PREFIX");
        if (prefix != null && !prefix.isBlank()) {
            candidates.add(Path.of(prefix));
        }
        String local = System.getenv("LOCALAPPDATA");
        if (local != null) {
            candidates.add(Path.of(local, "fangcai-blog", "tessdata"));
        }
        candidates.add(Path.of("tessdata"));
        candidates.add(Path.of("C:\\Program Files\\Tesseract-OCR\\tessdata"));
        candidates.add(Path.of("/usr/share/tesseract-ocr/5/tessdata"));
        candidates.add(Path.of("/usr/share/tessdata"));
        for (Path dir : candidates) {
            if (Files.isRegularFile(dir.resolve("chi_sim.traineddata"))) {
                return dir;
            }
        }
        return null;
    }

    private static boolean isWindows() {
        return System.getProperty("os.name", "").toLowerCase(Locale.ROOT).contains("win");
    }

    private static double parse(String raw) {
        try {
            return Double.parseDouble(raw.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    private static void drain(InputStream in) throws IOException {
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            while (reader.readLine() != null) {
                // 丢掉识别进程输出，避免阻塞
            }
        }
    }

    private static void deleteTree(Path dir) {
        if (dir == null) {
            return;
        }
        try (var walk = Files.walk(dir)) {
            walk.sorted(Comparator.reverseOrder()).forEach(path -> {
                try {
                    Files.deleteIfExists(path);
                } catch (IOException ignored) {
                }
            });
        } catch (IOException ignored) {
        }
    }

    record WinLine(double x, double y, double w, double h, String text) {
    }
}
