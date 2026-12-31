package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.ArticleDetailMapper;
import cn.fangcai.blog.core.mapper.ArticleMapper;
import cn.fangcai.blog.core.mapper.BootcampMapper;
import cn.fangcai.blog.core.mapper.MediaFileMapper;
import cn.fangcai.blog.core.mapper.MediaFileRefMapper;
import cn.fangcai.blog.core.mapper.QuestionMapper;
import cn.fangcai.blog.core.model.entity.Article;
import cn.fangcai.blog.core.model.entity.ArticleDetail;
import cn.fangcai.blog.core.model.entity.Bootcamp;
import cn.fangcai.blog.core.model.entity.MediaFile;
import cn.fangcai.blog.core.model.entity.MediaFileRef;
import cn.fangcai.blog.core.model.entity.Question;
import cn.fangcai.blog.uitls.MediaMarkdown;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 保存文章、试题或训练营时，从 Markdown、文章头图和训练营主图解析上传文件和视频，写入引用关系。
 * 编辑后去掉的引用删除对应行；同一文件被多处引用分别记下。
 */
@Service
@RequiredArgsConstructor
public class MediaRefService {

    public static final String OWNER_ARTICLE = "article";
    public static final String OWNER_QUESTION = "question";
    public static final String OWNER_BOOTCAMP = "bootcamp";

    private final MediaFileMapper files;
    private final MediaFileRefMapper refs;
    private final ArticleMapper articles;
    private final ArticleDetailMapper details;
    private final QuestionMapper questions;
    private final BootcampMapper bootcamps;

    @Transactional
    public void syncArticle(Integer articleId, String title, String markdown, String picture) {
        Map<String, String> fields = new HashMap<>();
        fields.put("contentMd", markdown == null ? "" : markdown);
        fields.put("picture", picture == null ? "" : picture);
        replace(OWNER_ARTICLE, articleId, title, fields);
    }

    @Transactional
    public void syncBootcamp(Integer bootcampId, String title, String picture) {
        Map<String, String> fields = new HashMap<>();
        fields.put("picture", picture == null ? "" : picture);
        replace(OWNER_BOOTCAMP, bootcampId, title, fields);
    }

    @Transactional
    public void syncQuestion(Question q) {
        if (q == null || q.getId() == null) {
            return;
        }
        Map<String, String> fields = new HashMap<>();
        fields.put("intro", q.getIntro());
        fields.put("answer", q.getAnswer());
        fields.put("analysis", q.getAnalysis());
        replace(OWNER_QUESTION, q.getId(), q.getName(), fields);
    }

    @Transactional
    public void clearOwner(String ownerType, Integer ownerId) {
        if (ownerId == null) {
            return;
        }
        refs.delete(Wrappers.<MediaFileRef>lambdaQuery()
                .eq(MediaFileRef::getOwnerType, ownerType)
                .eq(MediaFileRef::getOwnerId, ownerId));
    }

    public long count(Integer mediaFileId) {
        return refs.selectCount(Wrappers.<MediaFileRef>lambdaQuery()
                .eq(MediaFileRef::getMediaFileId, mediaFileId));
    }

    public List<MediaFileRef> list(Integer mediaFileId) {
        return refs.selectList(Wrappers.<MediaFileRef>lambdaQuery()
                .eq(MediaFileRef::getMediaFileId, mediaFileId)
                .orderByAsc(MediaFileRef::getOwnerType)
                .orderByAsc(MediaFileRef::getOwnerId)
                .orderByAsc(MediaFileRef::getField));
    }

    /** 按现有文章正文、文章头图、训练营主图和试题正文重建引用，供启动时补齐历史数据。 */
    @Transactional
    public void rebuildAll() {
        List<Article> articleRows = articles.selectList(Wrappers.<Article>lambdaQuery());
        for (Article article : articleRows) {
            ArticleDetail detail = details.selectById(article.getId());
            syncArticle(article.getId(), article.getTitle(),
                    detail == null ? "" : detail.getContentMd(), article.getPicture());
        }
        List<Question> questionRows = questions.selectList(Wrappers.<Question>lambdaQuery());
        for (Question q : questionRows) {
            syncQuestion(q);
        }
        List<Bootcamp> bootcampRows = bootcamps.selectList(Wrappers.<Bootcamp>lambdaQuery());
        for (Bootcamp bootcamp : bootcampRows) {
            syncBootcamp(bootcamp.getId(), bootcamp.getTitle(), bootcamp.getPicture());
        }
        for (MediaFileRef row : refs.selectList(Wrappers.<MediaFileRef>lambdaQuery())) {
            boolean alive = OWNER_ARTICLE.equals(row.getOwnerType())
                    ? articles.selectById(row.getOwnerId()) != null
                    : OWNER_QUESTION.equals(row.getOwnerType())
                    ? questions.selectById(row.getOwnerId()) != null
                    : OWNER_BOOTCAMP.equals(row.getOwnerType()) && bootcamps.selectById(row.getOwnerId()) != null;
            if (!alive) {
                refs.deleteById(row.getId());
            }
        }
    }

    private void replace(String ownerType, Integer ownerId, String title, Map<String, String> fields) {
        if (ownerId == null) {
            return;
        }
        String ownerTitle = title == null ? "" : title;
        if (ownerTitle.length() > 128) {
            ownerTitle = ownerTitle.substring(0, 128);
        }
        Set<String> wanted = new HashSet<>();
        Map<String, Set<Integer>> fieldFiles = new HashMap<>();
        for (Map.Entry<String, String> e : fields.entrySet()) {
            Set<Integer> ids = resolve(MediaMarkdown.storedNames(e.getValue()));
            fieldFiles.put(e.getKey(), ids);
            for (Integer id : ids) {
                wanted.add(e.getKey() + ":" + id);
            }
        }
        List<MediaFileRef> existing = refs.selectList(Wrappers.<MediaFileRef>lambdaQuery()
                .eq(MediaFileRef::getOwnerType, ownerType)
                .eq(MediaFileRef::getOwnerId, ownerId));
        Set<String> have = new HashSet<>();
        for (MediaFileRef row : existing) {
            String key = row.getField() + ":" + row.getMediaFileId();
            if (!wanted.contains(key)) {
                refs.deleteById(row.getId());
            } else {
                have.add(key);
                if (!ownerTitle.equals(row.getOwnerTitle())) {
                    row.setOwnerTitle(ownerTitle);
                    refs.updateById(row);
                }
            }
        }
        for (Map.Entry<String, Set<Integer>> e : fieldFiles.entrySet()) {
            for (Integer fileId : e.getValue()) {
                String key = e.getKey() + ":" + fileId;
                if (have.contains(key)) {
                    continue;
                }
                MediaFileRef row = new MediaFileRef();
                row.setMediaFileId(fileId);
                row.setOwnerType(ownerType);
                row.setOwnerId(ownerId);
                row.setField(e.getKey());
                row.setOwnerTitle(ownerTitle);
                refs.insert(row);
            }
        }
    }

    private Set<Integer> resolve(Set<String> storedNames) {
        Set<Integer> ids = new HashSet<>();
        if (storedNames.isEmpty()) {
            return ids;
        }
        List<MediaFile> found = files.selectList(Wrappers.<MediaFile>lambdaQuery()
                .in(MediaFile::getStoredName, storedNames));
        for (MediaFile m : found) {
            ids.add(m.getId());
        }
        return ids;
    }
}
