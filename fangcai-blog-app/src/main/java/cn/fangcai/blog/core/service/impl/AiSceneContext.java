package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.ArticleDetailMapper;
import cn.fangcai.blog.core.mapper.ArticleMapper;
import cn.fangcai.blog.core.mapper.LearnCardMapper;
import cn.fangcai.blog.core.mapper.ThesisMapper;
import cn.fangcai.blog.core.mapper.ThesisProjectMapper;
import cn.fangcai.blog.core.model.entity.AiChat;
import cn.fangcai.blog.core.model.entity.AiSkill;
import cn.fangcai.blog.core.model.entity.Article;
import cn.fangcai.blog.core.model.entity.ArticleDetail;
import cn.fangcai.blog.core.model.entity.LearnCard;
import cn.fangcai.blog.core.model.entity.Thesis;
import cn.fangcai.blog.core.model.entity.ThesisProject;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.uitls.PlainText;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.LinkedHashMap;
import java.util.Map;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/** 按场景读取文章、项目、题目或论文，供对话作为上下文。 */
@Component
@RequiredArgsConstructor
class AiSceneContext {

    private static final TypeReference<Map<String, Integer>> MAP = new TypeReference<>() {
    };

    private final ArticleMapper articleMapper;
    private final ArticleDetailMapper articleDetailMapper;
    private final LearnCardMapper learnCardMapper;
    private final ThesisProjectMapper projectMapper;
    private final ThesisMapper thesisMapper;
    private final PracticeService practice;
    private final ObjectMapper mapper;

    String payload(StudioReq.ChatSend req, AiChat chat) {
        if (chat != null && chat.getContextPayload() != null && !chat.getContextPayload().isBlank()) {
            return chat.getContextPayload();
        }
        Map<String, Integer> ids = new LinkedHashMap<>();
        put(ids, "articleId", req.getArticleId());
        put(ids, "learnCardId", req.getLearnCardId());
        put(ids, "projectId", req.getProjectId());
        put(ids, "thesisId", req.getThesisId());
        put(ids, "recordId", req.getRecordId());
        put(ids, "paperId", req.getPaperId());
        put(ids, "questionId", req.getQuestionId());
        if (ids.isEmpty()) {
            return "";
        }
        try {
            return mapper.writeValueAsString(ids);
        } catch (Exception e) {
            throw badRequest("场景上下文无效");
        }
    }

    String text(AiSkill skill, String payload, Integer userId) {
        String kind = skill == null || skill.getContextKind() == null || skill.getContextKind().isBlank()
                ? "none" : skill.getContextKind();
        boolean need = skill != null && skill.getNeedContext() != null && skill.getNeedContext() == 1;
        Map<String, Integer> ids = read(payload);
        if (!need && "none".equals(kind)) {
            if (ids.get("questionId") != null && (ids.get("recordId") != null || ids.get("paperId") != null)) {
                return practice.agentContext(ids.get("recordId"), ids.get("paperId"), ids.get("questionId"), userId);
            }
            return "";
        }
        return switch (kind) {
            case "article" -> articleText(ids, userId);
            case "project" -> projectText(ids, userId);
            case "question" -> questionText(ids, userId);
            case "thesis" -> thesisText(ids, userId);
            default -> {
                if (need) {
                    throw badRequest(hint(skill));
                }
                yield "";
            }
        };
    }

    static String hint(AiSkill skill) {
        if (skill != null && skill.getEntryHint() != null && !skill.getEntryHint().isBlank()) {
            return skill.getEntryHint();
        }
        return "该场景需要先选择上下文，请从对应页面进入";
    }

    boolean materialsReady(Integer userId) {
        return latestReadyProject(userId) != null;
    }

    private ThesisProject latestReadyProject(Integer userId) {
        if (userId == null) {
            return null;
        }
        return projectMapper.selectList(Wrappers.<ThesisProject>lambdaQuery()
                        .eq(ThesisProject::getUserId, userId)
                        .orderByDesc(ThesisProject::getEditTime, ThesisProject::getId))
                .stream()
                .filter(p -> ProjectMaterialSkill.materialsReady(p.getSummary()))
                .findFirst()
                .orElse(null);
    }

    private String articleText(Map<String, Integer> ids, Integer userId) {
        Integer articleId = ids.get("articleId");
        Integer cardId = ids.get("learnCardId");
        StringBuilder out = new StringBuilder();
        if (cardId != null) {
            LearnCard card = learnCardMapper.selectById(cardId);
            if (card == null || card.getStatus() == null || card.getStatus() != 1) {
                throw badRequest("知识卡片不存在或未发布");
            }
            out.append("当前知识卡片：").append(card.getTitle()).append('\n');
            if (card.getSummary() != null && !card.getSummary().isBlank()) {
                out.append(card.getSummary()).append('\n');
            }
            if (card.getContent() != null && !card.getContent().isBlank()) {
                out.append(clip(card.getContent())).append('\n');
            }
            if (articleId == null) {
                articleId = card.getArticleId();
            }
        }
        if (articleId == null) {
            throw badRequest("请从文章详情进入吧");
        }
        Article article = articleMapper.selectById(articleId);
        if (article == null || article.getStatus() == null || article.getStatus() != 1) {
            throw badRequest("文章不存在或未发布");
        }
        ArticleDetail detail = articleDetailMapper.selectById(articleId);
        out.append("当前文章：").append(article.getTitle()).append('\n');
        if (article.getSummary() != null && !article.getSummary().isBlank()) {
            out.append(article.getSummary()).append('\n');
        }
        if (detail != null && detail.getContentMd() != null) {
            out.append(clip(detail.getContentMd()));
        }
        ThesisProject project = latestReadyProject(userId);
        if (project != null) {
            out.append("\n当前项目：").append(project.getName()).append('\n');
            out.append("项目素材：\n").append(clipProject(nvl(project.getSummary())));
        }
        return out.toString().strip();
    }

    private String projectText(Map<String, Integer> ids, Integer userId) {
        Integer id = ids.get("projectId");
        if (id == null) {
            throw badRequest("请从项目素材编辑页进入哟");
        }
        ThesisProject p = projectMapper.selectById(id);
        if (p == null || !userId.equals(p.getUserId())) {
            throw badRequest("项目不存在");
        }
        return ("当前项目：" + p.getName()
                + "\n担任角色：" + nvl(p.getRoleName())
                + "\n项目周期：" + nvl(p.getPeriod())
                + "\n项目内容：\n" + clipProject(nvl(p.getSummary()))).strip();
    }

    private String questionText(Map<String, Integer> ids, Integer userId) {
        Integer questionId = ids.get("questionId");
        if (questionId == null || (ids.get("recordId") == null && ids.get("paperId") == null)) {
            throw badRequest("请从真题详情页进入哟");
        }
        return practice.agentContext(ids.get("recordId"), ids.get("paperId"), questionId, userId);
    }

    private String thesisText(Map<String, Integer> ids, Integer userId) {
        Integer id = ids.get("thesisId");
        if (id == null) {
            throw badRequest("请从论文写作详情页进入");
        }
        Thesis t = thesisMapper.selectById(id);
        if (t == null || !userId.equals(t.getUserId())) {
            throw badRequest("论文不存在");
        }
        StringBuilder out = new StringBuilder();
        out.append("当前论文：").append(t.getTitle()).append('\n');
        if (t.getSummary() != null && !t.getSummary().isBlank()) {
            out.append("摘要：").append(t.getSummary()).append('\n');
        }
        out.append("正文：\n").append(clip(nvl(t.getContent())));
        if (t.getProjectId() != null) {
            ThesisProject p = projectMapper.selectById(t.getProjectId());
            if (p != null && userId.equals(p.getUserId())) {
                out.append("\n关联项目：").append(p.getName()).append('\n').append(clip(nvl(p.getSummary())));
            }
        }
        if (t.getReviewComment() != null && !t.getReviewComment().isBlank()) {
            out.append("\n批阅意见：").append(t.getReviewComment());
        }
        return out.toString().strip();
    }

    private Map<String, Integer> read(String payload) {
        if (payload == null || payload.isBlank()) {
            return Map.of();
        }
        try {
            Map<String, Integer> ids = mapper.readValue(payload, MAP);
            return ids == null ? Map.of() : ids;
        } catch (Exception e) {
            throw badRequest("场景上下文无效");
        }
    }

    private static void put(Map<String, Integer> ids, String key, Integer value) {
        if (value != null) {
            ids.put(key, value);
        }
    }

    private static String clip(String text) {
        String clean = PlainText.clean(text);
        return clean.length() <= 4000 ? clean : clean.substring(0, 4000);
    }

    private static String clipProject(String text) {
        String clean = PlainText.clean(text);
        return clean.length() <= 16000 ? clean : clean.substring(0, 16000);
    }

    private static String nvl(String s) {
        return s == null ? "" : s;
    }
}
