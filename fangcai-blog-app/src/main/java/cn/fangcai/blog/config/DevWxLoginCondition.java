package cn.fangcai.blog.config;

import org.springframework.context.annotation.Condition;
import org.springframework.context.annotation.ConditionContext;
import org.springframework.core.env.Environment;
import org.springframework.core.type.AnnotatedTypeMetadata;

/**
 * 本地微信登录测试流程的启用条件。
 * application.yml 默认激活 dev，因此仅靠 profile 不足以隔离生产环境，
 * 必须同时满足：只激活 dev 这一个 profile，并且启动时显式打开开关。
 */
public class DevWxLoginCondition implements Condition {

    public static final String ENABLED_PROPERTY = "blog-app-config.dev-wx-login-enabled";

    @Override
    public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
        return isEnabled(context.getEnvironment());
    }

    public static boolean isEnabled(Environment environment) {
        String[] profiles = environment.getActiveProfiles();
        return profiles.length == 1
                && "dev".equals(profiles[0])
                && "true".equalsIgnoreCase(environment.getProperty(ENABLED_PROPERTY, "false"));
    }
}
