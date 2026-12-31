package cn.fangcai.blog.uitls;

/**
 * 媒体文件的实际存放位置。校验仍由 {@link MediaStorage} 完成，这里只负责读写字节。
 */
public interface ObjectBlobStore {

    String type();

    void put(String storedName, String contentType, byte[] data);

    byte[] get(String storedName);

    void delete(String storedName);
}
