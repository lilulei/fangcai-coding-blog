package cn.fangcai.blog.controller;

import cn.fangcai.blog.config.DevWxLoginCondition;
import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.service.ICacheService;
import cn.fangcai.blog.uitls.CacheKeyFactory;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import cn.hutool.core.util.StrUtil;
import io.swagger.v3.oas.annotations.Hidden;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Conditional;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.security.SecureRandom;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * 本地开发用的微信登录模拟：代替公众号下发一次性验证码，
 * 之后仍走正式的 /login/loginByWxCode 完成登录。
 * 只为带固定前缀的测试身份发码，不能冒用已有的真实账号。
 */
@Hidden
@Slf4j
@RestController
@RequestMapping("/dev/wx-login")
@Conditional(DevWxLoginCondition.class)
public class DevWxLoginController {

    static final String OPEN_ID_PREFIX = "dev-wx-mock-";
    static final int EXPIRE_SECONDS = 60;

    private static final Pattern ALIAS_PATTERN = Pattern.compile("^[A-Za-z0-9_-]{1,32}$");
    private static final Set<String> LOOPBACK_ADDRS = Set.of("127.0.0.1", "::1", "0:0:0:0:0:0:0:1");
    private static final Set<String> LOOPBACK_HOSTS = Set.of("127.0.0.1", "localhost", "[::1]", "::1");
    private static final List<String> PROXY_HEADERS = List.of("X-Forwarded-For", "X-Real-IP", "Forwarded", "X-Forwarded-Host");
    private static final SecureRandom RANDOM = new SecureRandom();

    private final ICacheService cacheService;
    private final Environment environment;

    public DevWxLoginController(ICacheService cacheService, Environment environment) {
        this.cacheService = cacheService;
        this.environment = environment;
        log.warn("本地微信登录测试流程已开启（{}=true），仅限本机开发使用", DevWxLoginCondition.ENABLED_PROPERTY);
    }

    @PostMapping("/code")
    @FcNotCheckLogin
    public FcResult<Map<String, Object>> issueCode(@RequestBody(required = false) Map<String, String> body,
                                                   HttpServletRequest request) {
        if (!isAvailable(environment, request)) {
            throw new FcBusinessException(BlogErrorCodeEnum.DEV_WX_LOGIN_FORBIDDEN);
        }
        String alias = body == null ? null : body.get("alias");
        if (StrUtil.isBlank(alias)) {
            alias = "tester";
        }
        alias = alias.trim();
        if (!ALIAS_PATTERN.matcher(alias).matches()) {
            throw new FcBusinessException(BlogErrorCodeEnum.DEV_WX_LOGIN_ALIAS_INVALID);
        }

        String code;
        do {
            code = String.format("%06d", RANDOM.nextInt(1_000_000));
        } while (cacheService.get(CacheKeyFactory.getWxLoginKey(code)) != null);
        cacheService.put(CacheKeyFactory.getWxLoginKey(code), OPEN_ID_PREFIX + alias, EXPIRE_SECONDS);

        return FcResult.SUCCESS(Map.of("wxCode", code, "expireSeconds", EXPIRE_SECONDS));
    }

    /**
     * 开关已打开，且请求来自本机直连（或本机 Vite 代理），不接受反向代理转发和外部来源。
     */
    public static boolean isAvailable(Environment environment, HttpServletRequest request) {
        if (!DevWxLoginCondition.isEnabled(environment)) {
            return false;
        }
        if (!LOOPBACK_ADDRS.contains(request.getRemoteAddr()) || !LOOPBACK_HOSTS.contains(request.getServerName())) {
            return false;
        }
        for (String header : PROXY_HEADERS) {
            if (request.getHeader(header) != null) {
                return false;
            }
        }
        String origin = request.getHeader("Origin");
        if (StrUtil.isNotEmpty(origin)) {
            try {
                String host = URI.create(origin).getHost();
                return host != null && LOOPBACK_HOSTS.contains(host);
            } catch (IllegalArgumentException e) {
                return false;
            }
        }
        return true;
    }
}
