package cn.fangcai.blog.controller;

import cn.fangcai.blog.config.DevWxLoginCondition;
import cn.fangcai.blog.core.service.ICacheService;
import cn.fangcai.blog.core.service.impl.LocalCacheServiceImpl;
import cn.fangcai.blog.uitls.CacheKeyFactory;
import cn.fangcai.common.model.exception.FcBusinessException;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.mock.web.MockHttpServletRequest;

import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DevWxLoginControllerTest {

    private static final String ENABLED = DevWxLoginCondition.ENABLED_PROPERTY + "=true";

    private final ApplicationContextRunner runner = new ApplicationContextRunner()
            .withBean(ICacheService.class, LocalCacheServiceImpl::new)
            .withUserConfiguration(DevWxLoginController.class);

    @Test
    void registeredOnlyInDevWithExplicitOptIn() {
        runner.withPropertyValues("spring.profiles.active=dev", ENABLED)
                .run(ctx -> assertThat(ctx).hasSingleBean(DevWxLoginController.class));
    }

    @Test
    void notRegisteredWithoutOptIn() {
        runner.withPropertyValues("spring.profiles.active=dev")
                .run(ctx -> assertThat(ctx).doesNotHaveBean(DevWxLoginController.class));
    }

    @Test
    void notRegisteredOutsideDevEvenWithOptIn() {
        for (String profiles : new String[]{"prod", "production", "test", "dev,prod"}) {
            runner.withPropertyValues("spring.profiles.active=" + profiles, ENABLED)
                    .run(ctx -> assertThat(ctx).doesNotHaveBean(DevWxLoginController.class));
        }
        runner.withPropertyValues(ENABLED)
                .run(ctx -> assertThat(ctx).doesNotHaveBean(DevWxLoginController.class));
    }

    @Test
    void issuesOneTimeCodeForPrefixedTestIdentity() {
        ICacheService cache = new LocalCacheServiceImpl();
        DevWxLoginController controller = new DevWxLoginController(cache, devEnv());
        MockHttpServletRequest request = localRequest();
        request.addHeader("Origin", "http://127.0.0.1:8173");

        String code = (String) controller.issueCode(Map.of("alias", "ToHeroAdmin"), request).getData().get("wxCode");

        assertThat(cache.getAndDel(CacheKeyFactory.getWxLoginKey(code)))
                .isEqualTo(DevWxLoginController.OPEN_ID_PREFIX + "ToHeroAdmin");
        assertThat(cache.get(CacheKeyFactory.getWxLoginKey(code))).isNull();
    }

    @Test
    void rejectsRemoteProxiedAndForeignRequests() {
        MockEnvironment env = devEnv();
        DevWxLoginController controller = new DevWxLoginController(new LocalCacheServiceImpl(), env);

        MockHttpServletRequest remote = localRequest();
        remote.setRemoteAddr("192.168.1.10");
        MockHttpServletRequest proxied = localRequest();
        proxied.addHeader("X-Forwarded-For", "127.0.0.1");
        MockHttpServletRequest publicHost = localRequest();
        publicHost.setServerName("example.com");
        MockHttpServletRequest foreignOrigin = localRequest();
        foreignOrigin.addHeader("Origin", "https://example.com");

        for (MockHttpServletRequest request : new MockHttpServletRequest[]{remote, proxied, publicHost, foreignOrigin}) {
            assertThat(DevWxLoginController.isAvailable(env, request)).isFalse();
            assertThatThrownBy(() -> controller.issueCode(null, request)).isInstanceOf(FcBusinessException.class);
        }
        assertThatThrownBy(() -> controller.issueCode(Map.of("alias", "a b"), localRequest()))
                .isInstanceOf(FcBusinessException.class);
    }

    private static MockEnvironment devEnv() {
        MockEnvironment env = new MockEnvironment().withProperty(DevWxLoginCondition.ENABLED_PROPERTY, "true");
        env.setActiveProfiles("dev");
        return env;
    }

    private static MockHttpServletRequest localRequest() {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRemoteAddr("127.0.0.1");
        request.setServerName("127.0.0.1");
        return request;
    }
}
