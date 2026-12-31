package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.MediaFileMapper;
import cn.fangcai.blog.core.model.entity.MediaFile;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.DocumentMarkdown;
import cn.fangcai.blog.uitls.LocalBlobStore;
import cn.fangcai.blog.uitls.MediaStorage;
import cn.fangcai.blog.uitls.MediaUploadLimits;
import cn.fangcai.blog.uitls.MinioBlobStore;
import cn.fangcai.blog.uitls.ObjectBlobStore;
import cn.fangcai.blog.uitls.OssBlobStore;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

@Service
public class MediaService {

    public static final String PUBLIC_PATH = "/community/public/media/";

    public record Stored(byte[] data, MediaStorage.Kind kind, String name) {
    }

    private final MediaFileMapper mapper;
    private final CommunitySupport support;
    private final SiteConfigService configs;
    private final MediaRefService refs;
    private final MediaUploadLimits limits;
    private final String contextPath;

    public MediaService(MediaFileMapper mapper, CommunitySupport support, SiteConfigService configs,
                        MediaRefService refs, MediaUploadLimits limits,
                        @Value("${server.servlet.context-path:}") String contextPath) {
        this.mapper = mapper;
        this.support = support;
        this.configs = configs;
        this.refs = refs;
        this.limits = limits;
        this.contextPath = contextPath;
    }

    public CommunityRes.MediaLimits limits() {
        return new CommunityRes.MediaLimits(limits.maxFileSize(), limits.maxVideoSize());
    }

    public CommunityRes.Media upload(MultipartFile file, Integer userId) {
        requireUser(userId);
        if (file == null) {
            throw badRequest("请选择要上传的文件");
        }
        MediaStorage.checkSize(file.getSize(), limits.ceiling(), limits.ceilingMessage());
        byte[] data;
        try {
            data = file.getBytes();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        MediaStorage.Kind kind = MediaStorage.detect(file.getOriginalFilename(), file.getContentType(), data,
                limits.maxFileSize(), limits.maxVideoSize());
        String storedName = UUID.randomUUID().toString().replace("-", "") + "." + kind.ext;
        ObjectBlobStore store = currentStore();
        MediaFile m = new MediaFile();
        m.setOriginalName(MediaStorage.displayName(file.getOriginalFilename()));
        m.setContentType(kind.mime);
        m.setFileSize((long) data.length);
        m.setUploaderId(userId);
        m.setUploadTime(now());
        m.setStoredName(storedName);
        m.setStorageType(store.type());
        store.put(storedName, kind.mime, data);
        try {
            mapper.insert(m);
        } catch (RuntimeException e) {
            store.delete(storedName);
            throw e;
        }
        return toRes(m, support.authors(List.of(userId)));
    }

    /** 先按现有上限保存原文件，再把文档内容转成 Markdown，供文章正文写入。 */
    public CommunityRes.MediaMarkdown convert(MultipartFile file, Integer userId) {
        CommunityRes.Media saved = upload(file, userId);
        String storedName = saved.url().substring(saved.url().lastIndexOf('/') + 1);
        int query = storedName.indexOf('?');
        if (query >= 0) {
            storedName = storedName.substring(0, query);
        }
        MediaStorage.Kind kind = MediaStorage.kindOfStored(storedName);
        if (kind == null || !kind.isDocument()) {
            throw badRequest("只能把 PDF、Word、TXT 或 Markdown 转成正文");
        }
        Stored stored = open(storedName);
        return new CommunityRes.MediaMarkdown(saved, DocumentMarkdown.convert(kind, stored.data()));
    }

    public FcPageRes<CommunityRes.Media> list(CommunityReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        String kind = trim(req.getKind());
        if (!kind.isEmpty() && !kind.equals("image") && !kind.equals("pdf") && !kind.equals("word")
                && !kind.equals("text") && !kind.equals("video")) {
            throw badRequest("文件类型无效");
        }
        Page<MediaFile> p = mapper.selectPage(page(req.getPage(), req.getPageSize()), Wrappers.<MediaFile>lambdaQuery()
                .like(!kw.isEmpty(), MediaFile::getOriginalName, kw)
                .likeRight(kind.equals("image"), MediaFile::getContentType, "image/")
                .eq(kind.equals("pdf"), MediaFile::getContentType, MediaStorage.Kind.PDF.mime)
                .in(kind.equals("word"), MediaFile::getContentType, MediaStorage.Kind.DOC.mime, MediaStorage.Kind.DOCX.mime)
                .in(kind.equals("text"), MediaFile::getContentType, MediaStorage.Kind.TXT.mime, MediaStorage.Kind.MD.mime)
                .likeRight(kind.equals("video"), MediaFile::getContentType, "video/")
                .orderByDesc(MediaFile::getId));
        Map<Integer, CommunityRes.Author> authors = support.authors(p.getRecords().stream().map(MediaFile::getUploaderId).toList());
        return pageRes(p, p.getRecords().stream().map(m -> toRes(m, authors)).toList());
    }

    public CommunityRes.MediaDetail detail(Integer id) {
        MediaFile m = mapper.selectById(id);
        if (m == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_NOT_FOUND);
        }
        Map<Integer, CommunityRes.Author> authors = support.authors(List.of(m.getUploaderId()));
        CommunityRes.Media base = toRes(m, authors);
        List<CommunityRes.MediaRef> items = refs.list(id).stream()
                .map(r -> new CommunityRes.MediaRef(r.getId(), r.getOwnerType(), r.getOwnerId(), r.getOwnerTitle(), r.getField()))
                .toList();
        return new CommunityRes.MediaDetail(base.id(), base.name(), base.contentType(), base.size(), base.url(),
                base.uploader(), base.time(), base.storageType(), base.refCount(), items);
    }

    /**
     * 引用数量来自引用表。大于 0 时拒绝删除。
     * 先物理删除存储对象，成功后再逻辑删除数据库记录；物理删除失败时不改删除标记。
     */
    public void delete(Integer id) {
        MediaFile m = mapper.selectById(id);
        if (m == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_NOT_FOUND);
        }
        long used = refs.count(id);
        if (used > 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_IN_USE);
        }
        try {
            storeOf(m.getStorageType()).delete(m.getStoredName());
        } catch (RuntimeException e) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_DELETE_FAILED);
        }
        mapper.deleteById(id);
    }

    public Stored open(String storedName) {
        MediaStorage.Kind kind = MediaStorage.kindOfStored(storedName);
        MediaFile m = kind == null ? null : mapper.selectOne(Wrappers.<MediaFile>lambdaQuery()
                .eq(MediaFile::getStoredName, storedName));
        byte[] data = m == null ? null : storeOf(m.getStorageType()).get(m.getStoredName());
        if (data == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MEDIA_NOT_FOUND);
        }
        return new Stored(data, kind, m.getOriginalName());
    }

    public int pdfPageCount(String storedName) {
        Stored stored = requirePdf(storedName);
        try (PDDocument doc = Loader.loadPDF(stored.data())) {
            return doc.getNumberOfPages();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** 把 PDF 的一页渲染成 PNG，供阅读页按原版式展示。页码从 1 开始。 */
    public byte[] pdfPagePng(String storedName, int page) {
        Stored stored = requirePdf(storedName);
        try (PDDocument doc = Loader.loadPDF(stored.data())) {
            if (page < 1 || page > doc.getNumberOfPages()) {
                throw badRequest("PDF 页码无效");
            }
            BufferedImage image = new PDFRenderer(doc).renderImageWithDPI(page - 1, 130);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            ImageIO.write(image, "png", out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private Stored requirePdf(String storedName) {
        Stored stored = open(storedName);
        if (stored.kind() != MediaStorage.Kind.PDF) {
            throw badRequest("只能预览 PDF");
        }
        return stored;
    }

    /** 每次上传读取当前配置，保存后立即生效 */
    private ObjectBlobStore currentStore() {
        return storeOf(configs.effective(SiteConfigService.Item.STORAGE_TYPE));
    }

    private ObjectBlobStore storeOf(String type) {
        if (type == null || type.isBlank() || type.equals("local")) {
            return new LocalBlobStore(new MediaStorage(configs.effective(SiteConfigService.Item.STORAGE_LOCAL_DIR)));
        }
        if (type.equals("minio")) {
            return new MinioBlobStore(
                    configs.effective(SiteConfigService.Item.STORAGE_MINIO_ENDPOINT),
                    configs.effective(SiteConfigService.Item.STORAGE_MINIO_ACCESS_KEY),
                    configs.effective(SiteConfigService.Item.STORAGE_MINIO_SECRET_KEY),
                    configs.effective(SiteConfigService.Item.STORAGE_MINIO_BUCKET));
        }
        if (type.equals("oss")) {
            return new OssBlobStore(
                    configs.effective(SiteConfigService.Item.STORAGE_OSS_ENDPOINT),
                    configs.effective(SiteConfigService.Item.STORAGE_OSS_ACCESS_KEY_ID),
                    configs.effective(SiteConfigService.Item.STORAGE_OSS_ACCESS_KEY_SECRET),
                    configs.effective(SiteConfigService.Item.STORAGE_OSS_BUCKET));
        }
        throw badRequest("存储位置只能是 local、minio 或 oss");
    }

    private CommunityRes.Media toRes(MediaFile m, Map<Integer, CommunityRes.Author> authors) {
        return new CommunityRes.Media(m.getId(), m.getOriginalName(), m.getContentType(), m.getFileSize(),
                publicUrl(m), author(authors, m.getUploaderId()).nickName(), m.getUploadTime(),
                m.getStorageType() == null || m.getStorageType().isBlank() ? "local" : m.getStorageType(),
                refs.count(m.getId()));
    }

    private String publicUrl(MediaFile m) {
        String base = "";
        if ("minio".equals(m.getStorageType())) {
            base = configs.effective(SiteConfigService.Item.STORAGE_MINIO_PUBLIC_URL);
        } else if ("oss".equals(m.getStorageType())) {
            base = configs.effective(SiteConfigService.Item.STORAGE_OSS_PUBLIC_URL);
        }
        if (base == null || base.isBlank()) {
            return contextPath + PUBLIC_PATH + m.getStoredName();
        }
        return base + "/" + m.getStoredName();
    }
}
