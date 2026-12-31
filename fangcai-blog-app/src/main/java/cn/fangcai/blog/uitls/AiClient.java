package cn.fangcai.blog.uitls;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.*;
import java.util.function.Consumer;

/**
 * 兼容 OpenAI Chat Completions 协议的最小客户端。
 * 密钥和接口地址都只来自服务端配置：地址若能在后台修改，持有模型管理权限的人就能把密钥引到自己的服务器。
 * 本类不提供密钥的读取方法，也不记录密钥、请求内容和上游响应正文。
 */
@Slf4j
@Component
public class AiClient {

    private static final ObjectMapper MAPPER = new ObjectMapper();
    private static final int MAX_RESPONSE = 1024 * 1024;
    private static final int MAX_REPLY = 20000;
    private static final Set<String> LOOPBACK = Set.of("127.0.0.1", "localhost", "[::1]");

    public record Message(String role, String content) {
    }

    public record Suggestion(int score, String comment) {
    }

    private final String apiKey;
    private final boolean urlPresent;
    private final URI endpoint;
    private final Duration timeout;
    private final HttpClient http;
    private final ExecutorService reader = Executors.newVirtualThreadPerTaskExecutor();

    @Autowired
    public AiClient(@Value("${FANGCAI_AI_API_KEY:}") String apiKey,
                    @Value("${FANGCAI_AI_BASE_URL:}") String baseUrl) {
        this(apiKey, baseUrl, Duration.ofSeconds(90));
    }

    public AiClient(String apiKey, String baseUrl, Duration timeout) {
        String key = apiKey == null ? "" : apiKey.strip();
        // 只接受可见 ASCII，避免非法请求头的异常信息带出密钥
        this.apiKey = key.matches("[\\x21-\\x7E]+") ? key : "";
        if (!key.isEmpty() && this.apiKey.isEmpty()) {
            log.warn("FANGCAI_AI_API_KEY 含有非法字符，AI 服务未启用");
        }
        String url = baseUrl == null ? "" : baseUrl.strip();
        this.urlPresent = !url.isEmpty();
        this.endpoint = endpoint(url);
        if (urlPresent && endpoint == null) {
            log.warn("FANGCAI_AI_BASE_URL 无效：需为 https 地址（本机地址可用 http），AI 服务未启用");
        }
        this.timeout = timeout;
        this.http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10))
                .followRedirects(HttpClient.Redirect.NEVER).build();
    }

    static URI endpoint(String url) {
        if (url.isEmpty()) {
            return null;
        }
        try {
            URI u = URI.create(url);
            if (u.getHost() == null || u.getRawUserInfo() != null || u.getRawQuery() != null || u.getRawFragment() != null) {
                return null;
            }
            String scheme = u.getScheme() == null ? "" : u.getScheme().toLowerCase();
            boolean ok = scheme.equals("https")
                    || (scheme.equals("http") && LOOPBACK.contains(u.getHost().toLowerCase()));
            return ok ? URI.create(url.replaceAll("/+$", "") + "/chat/completions") : null;
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    public boolean keyConfigured() {
        return !apiKey.isEmpty();
    }

    public boolean urlConfigured() {
        return urlPresent;
    }

    public boolean urlValid() {
        return endpoint != null;
    }

    public boolean configured() {
        return keyConfigured() && urlValid();
    }

    public void requireConfigured() {
        if (!configured()) {
            throw new FcBusinessException(BlogErrorCodeEnum.AI_NOT_CONFIGURED);
        }
    }

    public String complete(String model, BigDecimal temperature, int maxTokens, List<Message> messages) {
        requireConfigured();
        Future<String> task = reader.submit(() -> call(model, temperature, maxTokens, messages));
        try {
            return task.get(timeout.toMillis(), TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            task.cancel(true);
            Thread.currentThread().interrupt();
        } catch (TimeoutException e) {
            task.cancel(true);
            log.warn("AI 调用超时");
        } catch (ExecutionException e) {
            log.warn("AI 调用失败：{}", e.getCause() == null ? "unknown" : e.getCause().getClass().getSimpleName());
        }
        throw new FcBusinessException(BlogErrorCodeEnum.AI_CALL_FAILED);
    }

    /** 能流式就逐段回调；上游不支持流式时退回整段结果，并回调一次 */
    public String completeStream(String model, BigDecimal temperature, int maxTokens, List<Message> messages,
                                 Consumer<String> onDelta) {
        return completeStream(model, temperature, maxTokens, messages, onDelta, null);
    }

    /**
     * 可中断的流式调用。调用方取消 {@code handle} 后关闭上游连接，并抛出调用失败。
     */
    public String completeStream(String model, BigDecimal temperature, int maxTokens, List<Message> messages,
                                 Consumer<String> onDelta, StreamHandle handle) {
        requireConfigured();
        StreamHandle session = handle == null ? new StreamHandle() : handle;
        Future<String> task = reader.submit(() -> callStream(model, temperature, maxTokens, messages, onDelta, session));
        session.attach(task);
        try {
            String reply = task.get(timeout.toMillis(), TimeUnit.MILLISECONDS);
            if (session.cancelled()) {
                throw new FcBusinessException(BlogErrorCodeEnum.AI_CALL_FAILED);
            }
            return reply;
        } catch (InterruptedException e) {
            session.cancel();
            Thread.currentThread().interrupt();
        } catch (TimeoutException e) {
            session.cancel();
            log.warn("AI 调用超时");
        } catch (ExecutionException e) {
            if (!session.cancelled()) {
                log.warn("AI 调用失败：{}", e.getCause() == null ? "unknown" : e.getCause().getClass().getSimpleName());
            }
        }
        throw new FcBusinessException(BlogErrorCodeEnum.AI_CALL_FAILED);
    }

    /** 一次流式调用的取消开关。关闭响应流并中断读取线程。 */
    public static final class StreamHandle {
        private final java.util.concurrent.atomic.AtomicBoolean cancelled = new java.util.concurrent.atomic.AtomicBoolean();
        private volatile Future<?> task;
        private volatile InputStream body;

        public void cancel() {
            cancelled.set(true);
            Future<?> running = task;
            if (running != null) {
                running.cancel(true);
            }
            InputStream in = body;
            if (in != null) {
                try {
                    in.close();
                } catch (IOException ignored) {
                    // 关闭失败也视为已取消
                }
            }
        }

        public boolean cancelled() {
            return cancelled.get();
        }

        private void attach(Future<?> task) {
            this.task = task;
            if (cancelled.get()) {
                cancel();
            }
        }

        private void attach(InputStream body) throws IOException {
            this.body = body;
            if (cancelled.get()) {
                body.close();
                throw new IOException("cancelled");
            }
        }
    }

    private String call(String model, BigDecimal temperature, int maxTokens, List<Message> messages)
            throws IOException, InterruptedException {
        byte[] body = MAPPER.writeValueAsBytes(Map.of("model", model, "messages", messages,
                "temperature", temperature, "max_tokens", maxTokens, "stream", false));
        HttpRequest req = HttpRequest.newBuilder(endpoint).timeout(timeout)
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofByteArray(body)).build();
        HttpResponse<InputStream> res = http.send(req, HttpResponse.BodyHandlers.ofInputStream());
        try (InputStream in = res.body()) {
            if (res.statusCode() != 200) {
                log.warn("AI 服务返回状态码 {}", res.statusCode());
                throw new IOException("upstream status");
            }
            byte[] raw = in.readNBytes(MAX_RESPONSE + 1);
            if (raw.length > MAX_RESPONSE) {
                throw new IOException("response too large");
            }
            String reply = PlainText.clean(MAPPER.readTree(raw).path("choices").path(0)
                    .path("message").path("content").asText(""));
            if (reply.isEmpty()) {
                throw new IOException("empty reply");
            }
            return PlainText.abbreviate(reply.replace(apiKey, "***"), MAX_REPLY);
        }
    }

    private String callStream(String model, BigDecimal temperature, int maxTokens, List<Message> messages,
                              Consumer<String> onDelta, StreamHandle handle) throws IOException, InterruptedException {
        byte[] body = MAPPER.writeValueAsBytes(Map.of("model", model, "messages", messages,
                "temperature", temperature, "max_tokens", maxTokens, "stream", true));
        HttpRequest req = HttpRequest.newBuilder(endpoint).timeout(timeout)
                .header("Authorization", "Bearer " + apiKey)
                .header("Content-Type", "application/json")
                .header("Accept", "text/event-stream")
                .POST(HttpRequest.BodyPublishers.ofByteArray(body)).build();
        HttpResponse<InputStream> res = http.send(req, HttpResponse.BodyHandlers.ofInputStream());
        try (InputStream in = res.body()) {
            handle.attach(in);
            if (res.statusCode() != 200) {
                log.warn("AI 服务返回状态码 {}", res.statusCode());
                throw new IOException("upstream status");
            }
            String type = res.headers().firstValue("Content-Type").orElse("");
            if (!type.contains("text/event-stream")) {
                byte[] raw = in.readNBytes(MAX_RESPONSE + 1);
                if (handle.cancelled()) {
                    throw new IOException("cancelled");
                }
                if (raw.length > MAX_RESPONSE) {
                    throw new IOException("response too large");
                }
                String reply = cleanReply(MAPPER.readTree(raw).path("choices").path(0)
                        .path("message").path("content").asText(""));
                if (onDelta != null) {
                    onDelta.accept(reply);
                }
                return reply;
            }
            StringBuilder reply = new StringBuilder();
            try (java.io.BufferedReader reader = new java.io.BufferedReader(
                    new java.io.InputStreamReader(in, java.nio.charset.StandardCharsets.UTF_8))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    if (handle.cancelled() || Thread.currentThread().isInterrupted()) {
                        throw new IOException("cancelled");
                    }
                    consumeSse(line, reply, onDelta);
                    if (reply.length() > MAX_REPLY * 2) {
                        throw new IOException("response too large");
                    }
                }
            } catch (IOException e) {
                if (handle.cancelled() || Thread.currentThread().isInterrupted()) {
                    throw new IOException("cancelled", e);
                }
                throw e;
            }
            if (handle.cancelled()) {
                throw new IOException("cancelled");
            }
            return cleanReply(reply.toString());
        }
    }

    private void consumeSse(String line, StringBuilder reply, Consumer<String> onDelta) throws IOException {
        if (!line.startsWith("data:")) {
            return;
        }
        String data = line.substring(5).trim();
        if (data.isEmpty() || "[DONE]".equals(data)) {
            return;
        }
        JsonNode node = MAPPER.readTree(data);
        String delta = node.path("choices").path(0).path("delta").path("content").asText("");
        if (delta.isEmpty()) {
            delta = node.path("choices").path(0).path("message").path("content").asText("");
        }
        if (delta.isEmpty()) {
            return;
        }
        reply.append(delta);
        if (onDelta != null) {
            onDelta.accept(delta);
        }
    }

    private String cleanReply(String raw) throws IOException {
        String reply = PlainText.clean(raw == null ? "" : raw);
        if (reply.isEmpty()) {
            throw new IOException("empty reply");
        }
        return PlainText.abbreviate(reply.replace(apiKey, "***"), MAX_REPLY);
    }

    /** 解析模型返回的阅卷建议：{"score": 0-100, "comment": "..."}，允许外层带代码块 */
    public static Suggestion parseSuggestion(String reply) {
        int from = reply.indexOf('{');
        int to = reply.lastIndexOf('}');
        if (from >= 0 && to > from) {
            try {
                JsonNode n = MAPPER.readTree(reply.substring(from, to + 1));
                JsonNode s = n.path("score");
                String comment = PlainText.clean(n.path("comment").isTextual() ? n.path("comment").asText() : "");
                if (s.isNumber() && s.asDouble() >= 0 && s.asDouble() <= 100 && !comment.isEmpty()) {
                    return new Suggestion((int) Math.round(s.asDouble()), PlainText.abbreviate(comment, 3000));
                }
            } catch (IOException e) {
                // 统一按调用失败处理
            }
        }
        throw new FcBusinessException(BlogErrorCodeEnum.AI_CALL_FAILED);
    }

    @Override
    public String toString() {
        return "AiClient(configured=" + configured() + ")";
    }
}
