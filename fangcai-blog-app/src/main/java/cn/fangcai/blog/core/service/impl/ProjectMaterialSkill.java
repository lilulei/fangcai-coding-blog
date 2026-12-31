package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.model.entity.AiSkill;

/**
 * 项目素材智能体的两条快捷说法。按钮只填入原文，发送后才按当前项目名套用输出结构。
 * 样例里的章节只约束结构，正文必须按当前项目生成，不能把某一份样例当成唯一答案。
 */
final class ProjectMaterialSkill {

    static final String SKILL_NAME = "项目素材智能体";
    static final String LEARN_SKILL = "学习智能体";
    static final String GENERATE = "请直接根据我当前的项目名撰写素材";
    static final String OPTIMIZE_PREFIX = "请基于我当前已有的项目素材，进行优化完善";
    static final String MATERIALS_HINT =
            "你还没有完善项目素材。建议先维护“我的项目”，后再继续体验学习助手等智能体能力。";

    private ProjectMaterialSkill() {
    }

    static boolean isProjectSkill(AiSkill skill) {
        return skill != null && SKILL_NAME.equals(skill.getName());
    }

    static boolean isLearnSkill(AiSkill skill) {
        return skill != null && LEARN_SKILL.equals(skill.getName());
    }

    static boolean materialsReady(String summary) {
        return summary != null && !summary.isBlank();
    }

    /** 命中快捷说法时返回要追加的系统说明；其它提问返回 null。 */
    static Hit resolve(AiSkill skill, String content, String sceneText) {
        if (!isProjectSkill(skill) || content == null) {
            return null;
        }
        String text = content.strip();
        String project = projectName(sceneText);
        if (GENERATE.equals(text)) {
            return new Hit("project_generate", "按项目名撰写素材", generatePrompt(project));
        }
        if (text.startsWith(OPTIMIZE_PREFIX)) {
            return new Hit("project_optimize", "优化项目素材", optimizePrompt(project));
        }
        return null;
    }

    static String projectName(String sceneText) {
        if (sceneText == null || sceneText.isBlank()) {
            return "";
        }
        for (String line : sceneText.split("\\R")) {
            if (line.startsWith("当前项目：")) {
                return line.substring("当前项目：".length()).strip();
            }
        }
        return "";
    }

    static String generatePrompt(String projectName) {
        String name = projectName == null || projectName.isBlank() ? "当前项目" : projectName;
        return """
                用户选择了「我没有项目」，要求直接根据当前项目名撰写素材。
                当前项目名：%s
                请只围绕这个项目名撰写，不要套用其它项目的范文，也不要把任何样例项目写成唯一答案。
                项目内容可以为空；此时根据项目名合理展开，并标明这是按项目名整理的素材，不要编造用户未提供的个人任职经历。
                用 Markdown 输出，标题为「%s 项目素材」，并按下面章节组织，每节都要有标题：
                1. 项目背景（现状与痛点、建设必要性与目标）
                2. 建设范围与总体目标（覆盖对象与用户群体、目标能力清单、时间节点）
                3. 业务数据量估算（表格）
                4. 核心系统功能访问量情况（表格）
                5. 非功能性需求（表格，含核心效果指标）
                6. 系统功能需求（按当前项目拆分子系统或模块）
                7. 子系统之间的数据流向和关联关系
                """.formatted(name, name);
    }

    static String optimizePrompt(String projectName) {
        String name = projectName == null || projectName.isBlank() ? "当前项目" : projectName;
        return """
                用户要求优化当前已有的项目素材。当前项目名：%s
                请基于随后给出的当前项目内容优化完善，并遵循：
                1、已有内容中，符合事实依据和项目主题的，你应在保留事实的基础上进行规范化编写；
                2、不符合事实的内容，你直接进行删除重写即可。
                仍按项目素材章节输出：项目背景、建设范围与总体目标、业务数据量估算、核心系统功能访问量情况、非功能性需求、系统功能需求、子系统之间的数据流向和关联关系。
                内容必须对应当前项目名和已有素材，不要换成其它项目。
                """.formatted(name);
    }

    record Hit(String code, String name, String content) {
    }
}
