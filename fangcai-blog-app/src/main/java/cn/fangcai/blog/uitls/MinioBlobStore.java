package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import io.minio.BucketExistsArgs;
import io.minio.GetObjectArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;

import java.io.ByteArrayInputStream;
import java.io.InputStream;

/** MinIO 存储。连接信息由调用方传入，后台配置优先于环境变量 */
public class MinioBlobStore implements ObjectBlobStore {

    private final String endpoint;
    private final String accessKey;
    private final String secretKey;
    private final String bucket;
    private volatile MinioClient client;

    public MinioBlobStore(String endpoint, String accessKey, String secretKey, String bucket) {
        this.endpoint = endpoint;
        this.accessKey = accessKey;
        this.secretKey = secretKey;
        this.bucket = bucket;
    }

    @Override
    public String type() {
        return "minio";
    }

    @Override
    public void put(String storedName, String contentType, byte[] data) {
        try {
            client().putObject(PutObjectArgs.builder()
                    .bucket(bucket)
                    .object(storedName)
                    .stream(new ByteArrayInputStream(data), data.length, -1)
                    .contentType(contentType)
                    .build());
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("写入 MinIO 失败");
        }
    }

    @Override
    public byte[] get(String storedName) {
        try (InputStream in = client().getObject(GetObjectArgs.builder().bucket(bucket).object(storedName).build())) {
            return in.readAllBytes();
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public void delete(String storedName) {
        try {
            client().removeObject(RemoveObjectArgs.builder().bucket(bucket).object(storedName).build());
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("删除 MinIO 文件失败");
        }
    }

    private MinioClient client() {
        if (blank(endpoint) || blank(accessKey) || blank(secretKey) || blank(bucket)) {
            throw fail("MinIO 尚未配置，请在通用配置填写地址、Access Key、Secret Key 和 Bucket");
        }
        MinioClient current = client;
        if (current == null) {
            synchronized (this) {
                if (client == null) {
                    client = MinioClient.builder().endpoint(endpoint).credentials(accessKey, secretKey).build();
                }
                current = client;
            }
        }
        try {
            if (!current.bucketExists(BucketExistsArgs.builder().bucket(bucket).build())) {
                throw fail("MinIO 存储桶不存在：" + bucket);
            }
        } catch (FcBusinessException e) {
            throw e;
        } catch (Exception e) {
            throw fail("无法连接 MinIO");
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
