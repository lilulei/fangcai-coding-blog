package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import javax.imageio.stream.MemoryCacheImageInputStream;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.regex.Pattern;

/**
 * 媒体文件的校验与本地存储。
 * 类型由扩展名、声明的 MIME 和文件头共同判定；存储名由服务端生成，且只能落在存储目录内。
 */
public class MediaStorage {

    public static final long MAX_SIZE = 5L * 1024 * 1024;
    public static final long MAX_VIDEO_SIZE = 20L * 1024 * 1024;
    static final int MAX_DIMENSION = 10000;
    private static final Pattern STORED_NAME = Pattern.compile("[0-9a-f]{32}\\.(png|jpg|gif|webp|pdf|mp4|webm)");

    public enum Kind {
        PNG("png", "image/png", "png"),
        JPEG("jpg", "image/jpeg", "jpg", "jpeg"),
        GIF("gif", "image/gif", "gif"),
        WEBP("webp", "image/webp", "webp"),
        PDF("pdf", "application/pdf", "pdf"),
        MP4("mp4", "video/mp4", "mp4"),
        WEBM("webm", "video/webm", "webm");

        public final String ext;
        public final String mime;
        final Set<String> aliases;

        Kind(String ext, String mime, String... aliases) {
            this.ext = ext;
            this.mime = mime;
            this.aliases = Set.of(aliases);
        }

        public boolean isImage() {
            return this != PDF && this != MP4 && this != WEBM;
        }

        public boolean isVideo() {
            return this == MP4 || this == WEBM;
        }

        public long maxSize() {
            return isVideo() ? MAX_VIDEO_SIZE : MAX_SIZE;
        }

        static Kind ofExt(String ext) {
            return Arrays.stream(values()).filter(k -> k.aliases.contains(ext)).findFirst().orElse(null);
        }
    }

    private final Path root;

    public MediaStorage(String dir) {
        this.root = Path.of(dir).toAbsolutePath().normalize();
    }

    public static Kind kindOfStored(String storedName) {
        if (storedName == null || !STORED_NAME.matcher(storedName).matches()) {
            return null;
        }
        return Kind.ofExt(storedName.substring(33));
    }

    /** 只保留文件名部分，用于展示，不参与路径拼接 */
    public static String displayName(String original) {
        String name = PlainText.line(original).replace('\\', '/');
        name = name.substring(name.lastIndexOf('/') + 1).replaceAll("[<>:\"|?*]", "_").strip();
        if (name.isEmpty() || name.chars().allMatch(c -> c == '.')) {
            throw bad("文件名无效");
        }
        if (name.length() > 120) {
            name = name.substring(name.length() - 120);
            if (Character.isLowSurrogate(name.charAt(0))) {
                name = name.substring(1);
            }
        }
        return name;
    }

    public static void checkSize(long size) {
        checkSize(size, MAX_VIDEO_SIZE, "文件不能超过 20MB");
    }

    public static void checkSize(long size, long max, String message) {
        if (size <= 0) {
            throw bad("文件内容为空");
        }
        if (size > max) {
            throw bad(message);
        }
    }

    public static Kind detect(String originalName, String declaredType, byte[] data) {
        String name = displayName(originalName);
        int dot = name.lastIndexOf('.');
        Kind kind = dot < 0 ? null : Kind.ofExt(name.substring(dot + 1).toLowerCase(Locale.ROOT));
        if (kind == null) {
            throw bad("仅支持 PNG、JPG、GIF、WebP 图片、PDF、MP4 和 WebM");
        }
        checkSize(data == null ? 0 : data.length, kind.maxSize(),
                kind.isVideo() ? "视频不能超过 20MB" : "文件不能超过 5MB");
        String declared = declaredType == null ? "" : declaredType.split(";")[0].trim().toLowerCase(Locale.ROOT);
        if (!declared.isEmpty() && !declared.equals("application/octet-stream") && !declared.equals(kind.mime)) {
            throw bad("文件类型与扩展名不一致");
        }
        if (!matchesMagic(kind, data)) {
            throw bad("文件内容与扩展名不一致");
        }
        if (kind == Kind.PNG || kind == Kind.JPEG || kind == Kind.GIF) {
            checkDimensions(data);
        }
        return kind;
    }

    private static boolean matchesMagic(Kind kind, byte[] d) {
        return switch (kind) {
            case PNG -> starts(d, 0, new byte[]{(byte) 0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A});
            case JPEG -> starts(d, 0, new byte[]{(byte) 0xFF, (byte) 0xD8, (byte) 0xFF});
            case GIF -> starts(d, 0, ascii("GIF87a")) || starts(d, 0, ascii("GIF89a"));
            case WEBP -> d.length > 16 && starts(d, 0, ascii("RIFF")) && starts(d, 8, ascii("WEBPVP8"));
            case PDF -> starts(d, 0, ascii("%PDF-"));
            case MP4 -> d.length > 12 && starts(d, 4, ascii("ftyp"));
            case WEBM -> starts(d, 0, new byte[]{0x1A, 0x45, (byte) 0xDF, (byte) 0xA3});
        };
    }

    private static byte[] ascii(String s) {
        return s.getBytes(StandardCharsets.US_ASCII);
    }

    private static boolean starts(byte[] d, int offset, byte[] magic) {
        return d.length >= offset + magic.length
                && Arrays.equals(d, offset, offset + magic.length, magic, 0, magic.length);
    }

    /** 只读取图片头中的尺寸，不解码整张图 */
    private static void checkDimensions(byte[] data) {
        try (ImageInputStream in = new MemoryCacheImageInputStream(new ByteArrayInputStream(data))) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(in);
            if (!readers.hasNext()) {
                throw bad("图片文件已损坏");
            }
            ImageReader reader = readers.next();
            try {
                reader.setInput(in, true, true);
                int w = reader.getWidth(0);
                int h = reader.getHeight(0);
                if (w <= 0 || h <= 0 || w > MAX_DIMENSION || h > MAX_DIMENSION) {
                    throw bad("图片宽高不能超过 " + MAX_DIMENSION + " 像素");
                }
            } finally {
                reader.dispose();
            }
        } catch (IOException | IllegalArgumentException | IllegalStateException | IndexOutOfBoundsException e) {
            throw bad("图片文件已损坏");
        }
    }

    /** 解析存储路径；名称不合法或越出存储目录时返回 null */
    Path resolve(String storedName) {
        if (kindOfStored(storedName) == null) {
            return null;
        }
        Path path = root.resolve(storedName).normalize();
        return root.equals(path.getParent()) ? path : null;
    }

    public String save(Kind kind, byte[] data) {
        String name = UUID.randomUUID().toString().replace("-", "") + "." + kind.ext;
        try {
            Files.createDirectories(root);
            Files.write(resolve(name), data, StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE);
            return name;
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** 返回可读取的普通文件，不跟随符号链接 */
    public Path find(String storedName) {
        Path path = resolve(storedName);
        return path != null && Files.isRegularFile(path, LinkOption.NOFOLLOW_LINKS) ? path : null;
    }

    public void delete(String storedName) {
        Path path = resolve(storedName);
        if (path == null) {
            return;
        }
        try {
            Files.deleteIfExists(path);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static FcBusinessException bad(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }
}
