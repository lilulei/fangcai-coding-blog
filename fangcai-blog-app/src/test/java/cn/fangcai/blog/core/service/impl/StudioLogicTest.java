package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.controller.AiController;
import cn.fangcai.blog.controller.ThesisController;
import cn.fangcai.blog.controller.admin.StudioAdminController;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.uitls.AiClient;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.math.BigDecimal;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class StudioLogicTest {

    private static final String FAKE_KEY = "unit-test-placeholder";
    private static final List<AiClient.Message> MSG = List.of(new AiClient.Message("user", "你好"));

    @Test
    void unconfiguredClientRefusesToCall() {
        AiClient none = new AiClient("", "");
        assertThat(none.configured()).isFalse();
        assertThatThrownBy(() -> none.complete("m", BigDecimal.ONE, 100, MSG)).isInstanceOf(FcBusinessException.class);
        assertThat(new AiClient(FAKE_KEY, "").configured()).isFalse();
        assertThat(new AiClient("", "https://example.com/v1").configured()).isFalse();
        assertThat(new AiClient("bad\nkey", "https://example.com/v1").keyConfigured()).isFalse();
    }

    @Test
    void endpointMustBeHttpsExceptLoopback() {
        assertThat(new AiClient(FAKE_KEY, "https://example.com/v1/").configured()).isTrue();
        assertThat(new AiClient(FAKE_KEY, "http://127.0.0.1:9000/v1").configured()).isTrue();
        for (String bad : List.of("http://example.com/v1", "file:///etc/passwd", "https://u:p@example.com",
                "https://example.com/v1?x=1", "not a url")) {
            AiClient c = new AiClient(FAKE_KEY, bad);
            assertThat(c.urlConfigured()).isTrue();
            assertThat(c.configured()).as(bad).isFalse();
        }
        assertThat(new AiClient(FAKE_KEY, "https://example.com").toString()).doesNotContain(FAKE_KEY);
    }

    @Test
    void callsCompatibleEndpointAndHidesFailures() throws Exception {
        AtomicReference<String> auth = new AtomicReference<>();
        AtomicReference<String> reply = new AtomicReference<>(
                "{\"choices\":[{\"message\":{\"content\":\"回答 " + FAKE_KEY + "\"}}]}");
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/v1/chat/completions", ex -> {
            auth.set(ex.getRequestHeaders().getFirst("Authorization"));
            String r = reply.get();
            byte[] b = (r == null ? "upstream detail " + FAKE_KEY : r).getBytes(StandardCharsets.UTF_8);
            ex.sendResponseHeaders(r == null ? 401 : 200, b.length);
            ex.getResponseBody().write(b);
            ex.close();
        });
        server.start();
        try {
            AiClient c = new AiClient(FAKE_KEY, "http://127.0.0.1:" + server.getAddress().getPort() + "/v1/",
                    Duration.ofSeconds(5));
            assertThat(c.complete("m", BigDecimal.ONE, 100, MSG)).isEqualTo("回答 ***");
            assertThat(auth.get()).isEqualTo("Bearer " + FAKE_KEY);
            reply.set("{\"choices\":[]}");
            assertThatThrownBy(() -> c.complete("m", BigDecimal.ONE, 100, MSG)).isInstanceOf(FcBusinessException.class);
            reply.set(null);
            assertThatThrownBy(() -> c.complete("m", BigDecimal.ONE, 100, MSG))
                    .isInstanceOf(FcBusinessException.class).satisfies(e ->
                            assertThat(String.valueOf(e.getMessage())).doesNotContain(FAKE_KEY, "upstream"));
        } finally {
            server.stop(0);
        }
    }

    @Test
    void parsesGradingSuggestion() {
        AiClient.Suggestion s = AiClient.parseSuggestion("```json\n{\"score\": 81.6, \"comment\": \" 结构清楚 \"}\n```");
        assertThat(s.score()).isEqualTo(82);
        assertThat(s.comment()).isEqualTo("结构清楚");
        for (String bad : List.of("不错", "{\"score\": 120, \"comment\": \"x\"}", "{\"score\": \"80\", \"comment\": \"x\"}",
                "{\"score\": 80, \"comment\": \"\"}", "{oops}")) {
            assertThatThrownBy(() -> AiClient.parseSuggestion(bad)).isInstanceOf(FcBusinessException.class);
        }
    }

    @Test
    void countsWordsWithoutWhitespace() {
        assertThat(ThesisService.countWords("你好 世界\n\tab　c")).isEqualTo(7);
        assertThat(ThesisService.countWords(null)).isZero();
    }

    @Test
    void endpointsAreGuardedAndCarryNoSecrets() throws Exception {
        List<Method> admin = endpoints(StudioAdminController.class);
        assertThat(admin).isNotEmpty();
        for (String script : List.of("../upgrade/init-data.sql", "../upgrade/upgrade-ai-thesis.sql")) {
            String sql = Files.readString(Path.of(script));
            for (Method m : admin) {
                FcCheckAuth auth = m.getAnnotation(FcCheckAuth.class);
                assertThat(auth).as(m.getName()).isNotNull();
                assertThat(auth.type()).isEqualTo(FcCheckAuth.Type.AND);
                for (String code : auth.values()) {
                    assertThat(sql).contains("'" + code + "'");
                }
            }
        }
        for (Class<?> c : List.of(ThesisController.class, AiController.class, StudioAdminController.class)) {
            assertThat(c.isAnnotationPresent(FcNotCheckLogin.class)).isFalse();
            assertThat(endpoints(c)).isNotEmpty().noneMatch(m -> m.isAnnotationPresent(FcNotCheckLogin.class));
        }
        for (Class<?> outer : List.of(StudioReq.class, StudioRes.class)) {
            for (Class<?> c : outer.getDeclaredClasses()) {
                assertThat(Arrays.stream(c.getDeclaredFields()).map(Field::getName).map(String::toLowerCase))
                        .doesNotContain("userid", "apikey", "key", "baseurl", "endpoint", "secret", "token");
            }
        }
    }

    private static List<Method> endpoints(Class<?> c) {
        return Arrays.stream(c.getDeclaredMethods())
                .filter(m -> AnnotatedElementUtils.hasAnnotation(m, RequestMapping.class)).toList();
    }
}
