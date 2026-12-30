package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.aliyun.oss.OSS;
import com.aliyun.oss.OSSClientBuilder;
import com.aliyun.oss.model.OSSObject;
import com.aliyun.oss.model.ObjectMetadata;

import java.io.ByteArrayInputStream;

/** 阿里云 OSS 存储。地址和密钥只来自环境变量，不写入站点配置 */
public class OssBlobStore implements ObjectBlobStore {

    private final String endpoint;
    private final String accessKeyId;
    private final String accessKeySecret;
    private final String bucket;
    private volatile OSS client;

    public OssBlobStore(String endpoint, String accessKeyId, String accessKeySecret, String bucket) {
        this.endpoint = endpoint;
        this.accessKeyId = accessKeyId;
        this.accessKeySecret = accessKeySecret;
        this.bucket = bucket;
    }

    @Override
    public String type() {
        return "oss";
    }

    @Override
    public void put(String storedName, String contentType, byte[] data) {
        ObjectMetadata meta = new ObjectMetadata();
        meta.setContentLength(data.length);
        meta.setContentType(contentType);
        try {
            client().putObject(bucket, storedName, new ByteArrayInputStream(data), meta);
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("写入 OSS 失败");
        }
    }

    @Override
    public byte[] get(String storedName) {
        try {
            OSSObject obj = client().getObject(bucket, storedName);
            try (var in = obj.getObjectContent()) {
                return in.readAllBytes();
            }
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public void delete(String storedName) {
        try {
            client().deleteObject(bucket, storedName);
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("删除 OSS 文件失败");
        }
    }

    private OSS client() {
        if (blank(endpoint) || blank(accessKeyId) || blank(accessKeySecret) || blank(bucket)) {
            throw fail("OSS 尚未配置，请设置 FANGCAI_OSS_ENDPOINT、FANGCAI_OSS_ACCESS_KEY_ID、FANGCAI_OSS_ACCESS_KEY_SECRET 和 FANGCAI_OSS_BUCKET");
        }
        OSS current = client;
        if (current == null) {
            synchronized (this) {
                if (client == null) {
                    client = new OSSClientBuilder().build(endpoint, accessKeyId, accessKeySecret);
                }
                current = client;
            }
        }
        try {
            if (!current.doesBucketExist(bucket)) {
                throw fail("OSS 存储桶不存在：" + bucket);
            }
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("无法连接 OSS");
        }
        return current;
    }

    private static boolean blank(String s) {
        return s == null || s.isBlank();
    }

    private static FcBusinessException fail(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }
}
