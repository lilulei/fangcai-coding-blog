package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.model.entity.AiSkill;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ProjectMaterialSkillTest {

    private static AiSkill skill(String name) {
        AiSkill s = new AiSkill();
        s.setName(name);
        return s;
    }

    @Test
    void generateUsesCurrentProjectName() {
        AiSkill project = skill("项目素材智能体");
        ProjectMaterialSkill.Hit hit = ProjectMaterialSkill.resolve(
                project, "请直接根据我当前的项目名撰写素材", "当前项目：园区能耗监测台\n项目内容：");
        assertEquals("project_generate", hit.code());
        assertTrue(hit.content().contains("园区能耗监测台"));
        assertTrue(hit.content().contains("项目背景"));
        assertTrue(hit.content().contains("业务数据量估算"));
        assertTrue(hit.content().contains("数据流向"));
        assertFalse(hit.content().contains("iMaster"));
        assertNull(ProjectMaterialSkill.resolve(project, "帮我看看这段素材", "当前项目：园区能耗监测台"));
        assertNull(ProjectMaterialSkill.resolve(skill("学习智能体"),
                "请直接根据我当前的项目名撰写素材", "当前项目：园区能耗监测台"));
    }

    @Test
    void optimizeKeepsExistingRules() {
        ProjectMaterialSkill.Hit hit = ProjectMaterialSkill.resolve(
                skill("项目素材智能体"),
                """
                        请基于我当前已有的项目素材，进行优化完善，且应遵循如下规则：
                        1、已有内容中，符合事实依据和项目主题的，你应在保留事实的基础上进行规范化编写；
                        2、不符合事实的内容，你直接进行删除重写即可。""",
                "当前项目：社区图书漂流小站");
        assertEquals("project_optimize", hit.code());
        assertTrue(hit.content().contains("社区图书漂流小站"));
        assertTrue(hit.content().contains("保留事实"));
    }
}
