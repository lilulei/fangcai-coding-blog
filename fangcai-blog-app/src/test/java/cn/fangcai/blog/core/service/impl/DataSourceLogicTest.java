package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.controller.admin.DataSourceAdminController;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import java.lang.reflect.Method;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DataSourceLogicTest {

    @Test
    void sourceCodesStayDistinct() {
        DataSourceService.checkCode("a");
        DataSourceService.checkCode("b");
        DataSourceService.checkCode("fake");
        DataSourceService.checkCode("manual");
        DataSourceService.checkCode("ai");
        DataSourceService.checkCode("fangcaicoding");
        assertThatThrownBy(() -> DataSourceService.checkCode("A站")).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> DataSourceService.checkCode("")).isInstanceOf(FcBusinessException.class);
        assertThat(DataSourceService.TABLES.stream().map(DataSourceService.TableSpec::table))
                .contains("question", "paper", "ai_grading");
    }

    @Test
    void adminEndpointsDeclareAuth() throws Exception {
        assertThat(AnnotatedElementUtils.findMergedAnnotation(DataSourceAdminController.class, RequestMapping.class).value())
                .containsExactly("/admin/data-source");
        assertAuth("list", "dataSource:page");
        assertAuth("records", "dataSource:page");
        assertAuth("save", "dataSource:edit");
        assertAuth("delete", "dataSource:edit");
        assertAuth("export", "dataSource:export");
    }

    private static void assertAuth(String method, String code) throws Exception {
        Method found = null;
        for (Method m : DataSourceAdminController.class.getDeclaredMethods()) {
            if (m.getName().equals(method)) {
                found = m;
                break;
            }
        }
        assertThat(found).isNotNull();
        FcCheckAuth auth = AnnotatedElementUtils.findMergedAnnotation(found, FcCheckAuth.class);
        assertThat(auth).isNotNull();
        assertThat(auth.values()).contains(code);
    }
}
