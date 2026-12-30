package cn.fangcai.blog.core.service.impl;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class SolverSkillTest {

    private static final String EXPLAIN_RULE = """
            当前题: 这道题目,这道题,当前题目,当前这题,当前题,这一题,本题,这题
            讲解请求: 讲解,讲一下,讲下,讲讲,讲一遍,解析,解释,分析一下,分析下,怎么解,怎么做,如何解,如何做,解题思路,解题过程
            排除: 模拟题,出一道,类似题,题库,下一题,上一题,别的题,其他题,其它题
            单点: 考点是什么,答案是什么,选什么,对不对,是哪一个,知识点是什么
            短请求上限: 16
            """;

    private static final List<SolverSkill.Rule> RULES = List.of(
            new SolverSkill.Rule("keyword", "生成模拟题", "similar", "生成模拟题", "模拟题模板"),
            new SolverSkill.Rule("keyword", "讲解该题", "explain", "讲解该题", "讲解模板"),
            new SolverSkill.Rule("explain_current", EXPLAIN_RULE, "deep", "真题深度解析", "深度模板")
    );

    @Test
    void matchesSavedRules() {
        assertEquals("explain", SolverSkill.match("讲解该题", RULES).code());
        assertEquals("explain", SolverSkill.match("请讲解该题", RULES).code());
        assertEquals("similar", SolverSkill.match("生成模拟题", RULES).code());
        assertEquals("deep", SolverSkill.match("请把这题讲一下", RULES).code());
        assertEquals("deep", SolverSkill.match("给我讲解一下", RULES).code());
        assertNull(SolverSkill.match("这题的考点是什么", RULES));
        assertNull(SolverSkill.match("讲解该题库怎么用", RULES));
        assertNull(SolverSkill.match("", RULES));
        assertEquals("讲解模板", SolverSkill.match("讲解该题", RULES).content());
    }
}
