package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.MediaFileMapper;
import cn.fangcai.blog.core.model.entity.MediaFile;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.MediaStorage;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

@Service
public class MediaService {

    public static final String PUBLIC_PATH = "/community/public/media/";

    public record Stored(Path path, MediaStorage.Kind kind, String name) {
    }

    private final MediaFileMapper mapper;
    private final CommunitySupport support;
    private final MediaStorage storage;
    private final String contextPath;

    public MediaService(MediaFileMapper mapper, CommunitySupport support,
                        @Value("${blog-app-config.media-dir:./media-files}") String dir,
                        @Value("${server.servlet.context-path:}") String contextPath) {
        this.mapper = mapper;
        this.support = support;
        this.storage = new MediaStorage(dir);
        this.contextPath = contextPath;
    }

    public CommunityRes.Media upload(MultipartFile file, Integer userId) {
        requireUser(userId);
        if (file == null) {
            throw badRequest("请选择要上传的文件");
        }
        MediaStorage.checkSize(file.getSize());
        byte[] data;
        try {
            data = file.getBytes();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        MediaStorage.Kind kind = MediaStorage.detect(file.getOriginalFilename(), file.getContentType(), data);
        MediaFile m = new MediaFile();
        m.setOriginalName(MediaStorage.displayName(file.getOriginalFilename()));
        m.setContentType(kind.mime);
        m.setFileSize((long) data.length);
        m.setUploaderId(userId);
        m.setUploadTime(now());
        m.setStoredName(storage.save(kind, data));
        try {
            mapper.insert(m);
        } catch (RuntimeException e) {
            storage.delete(m.getStoredName());
            throw e;
        }
        return toRes(m, support.authors(List.of(userId)));
    }

    public FcPageRes<CommunityRes.Media> list(CommunityReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        String kind = trim(req.getKind());
        if (!kind.isEmpty() && !kind.equals("image") && !kind.equals("pdf")) {
            throw badRequest("文件类型无效");
        }
        Page<MediaFile> p = mapper.selectPage(page(req.getPage(), req.getPageSize()), Wrappers.<MediaFile>lambdaQuery()
                .like(!kw.isEmpty(), MediaFile::getOriginalName, kw)
                .likeRight(kind.equals("image"), MediaFile::getContentType, "image/")
                .eq(kind.equals("pdf"), MediaFile::getContentType, MediaStorage.Kind.PDF.mime)
                .orderByDesc(MediaFile::getId));
        Map<Integer, CommunityRes.Author> authors = support.authors(p.getRecords().stream().map(MediaFile::getUploaderId).toList());
        return pageRes(p, p.getRecords().stream().map(m -> toRes(m, authors)).toList());
    }

    public void delete(Integer id) {
        MediaFile m = mapper.selectById(id);
        if (m == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_NOT_FOUND);
        }
        mapper.deleteById(id);
        storage.delete(m.getStoredName());
    }

    public Stored open(String storedName) {
        MediaStorage.Kind kind = MediaStorage.kindOfStored(storedName);
        MediaFile m = kind == null ? null : mapper.selectOne(Wrappers.<MediaFile>lambdaQuery()
                .eq(MediaFile::getStoredName, storedName));
        Path path = m == null ? null : storage.find(m.getStoredName());
        if (path == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_NOT_FOUND);
        }
        return new Stored(path, kind, m.getOriginalName());
    }

    private CommunityRes.Media toRes(MediaFile m, Map<Integer, CommunityRes.Author> authors) {
        return new CommunityRes.Media(m.getId(), m.getOriginalName(), m.getContentType(), m.getFileSize(),
                contextPath + PUBLIC_PATH + m.getStoredName(), author(authors, m.getUploaderId()).nickName(),
                m.getUploadTime());
    }
}
