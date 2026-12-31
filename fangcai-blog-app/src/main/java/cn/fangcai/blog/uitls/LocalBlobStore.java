package cn.fangcai.blog.uitls;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;

/** 默认的本地磁盘存储 */
public class LocalBlobStore implements ObjectBlobStore {

    private final MediaStorage storage;

    public LocalBlobStore(MediaStorage storage) {
        this.storage = storage;
    }

    @Override
    public String type() {
        return "local";
    }

    @Override
    public void put(String storedName, String contentType, byte[] data) {
        Path path = storage.resolve(storedName);
        if (path == null) {
            throw new IllegalArgumentException("存储文件名无效");
        }
        try {
            Files.createDirectories(path.getParent());
            Files.write(path, data);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @Override
    public byte[] get(String storedName) {
        Path path = storage.find(storedName);
        if (path == null) {
            return null;
        }
        try {
            return Files.readAllBytes(path);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @Override
    public void delete(String storedName) {
        Path path = storage.resolve(storedName);
        if (path == null) {
            throw new IllegalArgumentException("存储文件名无效，未能删除本地文件");
        }
        try {
            Files.deleteIfExists(path);
        } catch (IOException e) {
            throw new UncheckedIOException("删除本地文件失败", e);
        }
        if (Files.exists(path)) {
            throw new IllegalStateException("本地文件删除后仍在磁盘上");
        }
    }
}
