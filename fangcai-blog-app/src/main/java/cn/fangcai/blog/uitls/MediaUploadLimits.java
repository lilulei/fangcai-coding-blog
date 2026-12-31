package cn.fangcai.blog.uitls;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.web.servlet.MultipartProperties;
import org.springframework.stereotype.Component;
import org.springframework.util.unit.DataSize;

/**
 * 上传大小上限。数值来自 application.yml，不在业务代码里写死。
 * spring.servlet.multipart 的上限不能小于图片、PDF、Word 和视频上限中的较大值。
 */
@Component
public class MediaUploadLimits {

    private final long maxFileSize;
    private final long maxVideoSize;

    public MediaUploadLimits(
            @Value("${blog-app-config.media-max-file-size}") DataSize maxFileSize,
            @Value("${blog-app-config.media-max-video-size}") DataSize maxVideoSize,
            MultipartProperties multipart) {
        this.maxFileSize = requirePositive(maxFileSize, "blog-app-config.media-max-file-size");
        this.maxVideoSize = requirePositive(maxVideoSize, "blog-app-config.media-max-video-size");
        long ceiling = ceiling();
        long multipartFile = bytes(multipart.getMaxFileSize());
        long multipartRequest = bytes(multipart.getMaxRequestSize());
        if (multipartFile >= 0 && multipartFile < ceiling) {
            throw new IllegalStateException("spring.servlet.multipart.max-file-size 不能小于图片、PDF、Word 和视频上限中的较大值 "
                    + label(ceiling));
        }
        if (multipartRequest >= 0 && multipartRequest < ceiling) {
            throw new IllegalStateException("spring.servlet.multipart.max-request-size 不能小于图片、PDF、Word 和视频上限中的较大值 "
                    + label(ceiling));
        }
    }

    public long maxFileSize() {
        return maxFileSize;
    }

    public long maxVideoSize() {
        return maxVideoSize;
    }

    /** 容器需要接住的最大文件大小 */
    public long ceiling() {
        return Math.max(maxFileSize, maxVideoSize);
    }

    public String fileMessage() {
        return "文件不能超过 " + label(maxFileSize);
    }

    public String videoMessage() {
        return "视频不能超过 " + label(maxVideoSize);
    }

    public String ceilingMessage() {
        return "文件不能超过 " + label(ceiling());
    }

    public static String label(long bytes) {
        if (bytes > 0 && bytes % (1024 * 1024) == 0) {
            return (bytes / (1024 * 1024)) + "MB";
        }
        if (bytes > 0 && bytes % 1024 == 0) {
            return (bytes / 1024) + "KB";
        }
        return bytes + "B";
    }

    private static long requirePositive(DataSize size, String key) {
        long bytes = size == null ? -1 : size.toBytes();
        if (bytes <= 0) {
            throw new IllegalStateException(key + " 必须大于 0");
        }
        return bytes;
    }

    private static long bytes(DataSize size) {
        return size == null ? -1 : size.toBytes();
    }
}
