package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.model.entity.AiSkill;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class StudyAgentSkillTest {

    private static AiSkill learn() {
        AiSkill s = new AiSkill();
        s.setName("学习智能体");
        return s;
    }

    @Test
    void applyCardUsesArticleAndScqa() {
        StudyAgentSkill.Hit hit = StudyAgentSkill.resolve(learn(), StudyAgentSkill.APPLY,
                "当前文章：系统分析今日讲义\n当前项目：社区图书漂流小站");
        assertEquals("study_apply", hit.code());
        assertTrue(hit.content().contains("系统分析今日讲义"));
        assertTrue(hit.content().contains("社区图书漂流小站"));
        assertTrue(hit.content().contains("知识图谱"));
        assertTrue(hit.content().contains("SCQA"));
        assertTrue(hit.content().contains("3 个匹配"));
    }

    @Test
    void knowledgeCardRefusesWithoutPoint() {
        assertTrue(StudyAgentSkill.refuseKnowledge(learn(), StudyAgentSkill.KNOWLEDGE));
        assertNull(StudyAgentSkill.resolve(learn(), StudyAgentSkill.KNOWLEDGE, "当前文章：系统分析今日讲义"));
        String filled = StudyAgentSkill.KNOWLEDGE + "缓存穿透";
        assertFalse(StudyAgentSkill.refuseKnowledge(learn(), filled));
        StudyAgentSkill.Hit hit = StudyAgentSkill.resolve(learn(), filled, "当前文章：系统分析今日讲义\n当前项目：社区图书漂流小站");
        assertEquals("study_knowledge", hit.code());
        assertTrue(hit.content().contains("缓存穿透"));
    }

    @Test
    void caseCardAsksForOneSimulation() {
        StudyAgentSkill.Hit hit = StudyAgentSkill.resolve(learn(), StudyAgentSkill.CASE,
                "当前文章：系统分析今日讲义\n当前项目：社区图书漂流小站");
        assertEquals("study_case", hit.code());
        assertTrue(hit.content().contains("案例模拟题"));
        assertNull(StudyAgentSkill.resolve(learn(), "随便问问", "当前文章：系统分析今日讲义"));
    }
}
