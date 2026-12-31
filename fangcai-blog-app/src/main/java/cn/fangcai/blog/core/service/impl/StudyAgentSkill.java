package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.model.entity.AiSkill;

/**
 * 学习智能体三个快捷卡片。按钮只填入原文，发送后才套用对应结构。
 * 「讲解指定的知识点」在用户没有补上具体知识点时直接拒绝，不调用模型。
 */
final class StudyAgentSkill {

    static final String SKILL_NAME = "学习智能体";
    static final String APPLY =
            "请问本文章讲解的技术，在我的项目有哪些使用场景？你需要按如下思路详解讲解：\n"
                    + "1、当前文章的技术知识图谱总结；\n"
                    + "2、基于3个匹配的业务场景 + 技术点，按 SCQA原则详细讲解；";
    static final String KNOWLEDGE =
            "对于这个知识点，请你按如下思路深度讲解（注意，若我在后面未提供具体的知识点，你必须直接拒绝回答）：\n"
                    + "1、使用生活中的例子，生动形象进行类比，让我理解该技术点；\n"
                    + "2、再分别说明该技术解决的问题、适用的业务场景；\n"
                    + "3、结合我的项目，匹配上一个最佳的场景，讲解技术的应用过程；\n"
                    + "4、最后总结该技术不适用的场景以及理由；\n"
                    + "对应的知识点是：";
    static final String CASE = "输出一道案例模拟题";
    static final String REFUSE = "你还没有给出具体的知识点。请在「对应的知识点是：」后面补上要讲解的知识点，我才能继续回答。";

    private StudyAgentSkill() {
    }

    static boolean isLearnSkill(AiSkill skill) {
        return skill != null && SKILL_NAME.equals(skill.getName());
    }

    static boolean refuseKnowledge(AiSkill skill, String content) {
        if (!isLearnSkill(skill) || content == null) {
            return false;
        }
        String text = content.strip();
        if (!text.startsWith(KNOWLEDGE) && !text.contains("对应的知识点是：")) {
            return false;
        }
        return knowledgePoint(text).isEmpty();
    }

    static Hit resolve(AiSkill skill, String content, String sceneText) {
        if (!isLearnSkill(skill) || content == null) {
            return null;
        }
        String text = content.strip();
        String article = articleTitle(sceneText);
        String project = projectName(sceneText);
        if (text.equals(APPLY) || text.startsWith(APPLY)) {
            return new Hit("study_apply", "技术在项目中的应用", applyPrompt(article, project));
        }
        if (text.startsWith(KNOWLEDGE) || text.contains("对应的知识点是：")) {
            String point = knowledgePoint(text);
            if (point.isEmpty()) {
                return null;
            }
            return new Hit("study_knowledge", "讲解指定的知识点", knowledgePrompt(article, project, point));
        }
        if (CASE.equals(text)) {
            return new Hit("study_case", "案例模拟题", casePrompt(article, project));
        }
        return null;
    }

    static String knowledgePoint(String text) {
        int at = text.lastIndexOf("对应的知识点是：");
        if (at < 0) {
            at = text.lastIndexOf("对应的知识点是:");
        }
        if (at < 0) {
            return "";
        }
        String tail = text.substring(at).replaceFirst("^对应的知识点是[:：]", "").strip();
        return tail;
    }

    static String articleTitle(String sceneText) {
        return labeled(sceneText, "当前文章：");
    }

    static String projectName(String sceneText) {
        String name = labeled(sceneText, "当前项目：");
        return name.isEmpty() ? "当前项目" : name;
    }

    private static String labeled(String sceneText, String prefix) {
        if (sceneText == null || sceneText.isBlank()) {
            return "";
        }
        for (String line : sceneText.split("\\R")) {
            if (line.startsWith(prefix)) {
                return line.substring(prefix.length()).strip();
            }
        }
        return "";
    }

    private static String applyPrompt(String article, String project) {
        String title = article.isEmpty() ? "当前文章" : article;
        return """
                用户点击了「技术在项目中的应用」。请结合项目素材和当前文章「%s」、项目「%s」讲解。
                开场先说明本次结合了项目素材和当前文章。
                第 1 部分：当前文章的技术知识图谱总结，用表格列出维度、方法论、对项目的映射。
                第 2 部分：给出 3 个匹配的业务场景，每个场景按 SCQA 详解，依次写背景、冲突、问题、解决方案，并点明对应技术点。
                最后总结，并建议把项目细节转成备考案例素材。
                内容必须对应当前文章和当前项目，不要套用其它文章或其它项目。
                """.formatted(title, project);
    }

    private static String knowledgePrompt(String article, String project, String point) {
        String title = article.isEmpty() ? "当前文章" : article;
        return """
                用户指定要讲解的知识点是：%s
                请结合当前文章「%s」和项目「%s」，按下面顺序输出：
                1、使用生活中的例子，生动形象进行类比，让读者理解该技术点；
                2、再分别说明该技术解决的问题、适用的业务场景；
                3、结合当前项目，匹配上一个最佳的场景，讲解技术的应用过程；
                4、最后总结该技术不适用的场景以及理由。
                """.formatted(point, title, project);
    }

    private static String casePrompt(String article, String project) {
        String title = article.isEmpty() ? "当前文章" : article;
        return """
                请根据当前文章「%s」和项目「%s」输出一道案例模拟题。
                依次给出：案例背景、问题、答题要点、参考解析。
                题目必须能用当前文章的技术点和当前项目素材来作答，不要换成其它项目。
                """.formatted(title, project);
    }

    record Hit(String code, String name, String content) {
    }
}
