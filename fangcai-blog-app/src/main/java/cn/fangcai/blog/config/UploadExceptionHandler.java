package cn.fangcai.blog.config;

import cn.fangcai.blog.uitls.MediaUploadLimits;
import cn.fangcai.common.model.dto.FcResult;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

/** 超过容器上传上限时返回明确提示。该异常发生在匹配控制器之前，因此不能限定控制器范围。 */
@RestControllerAdvice
@Order(Ordered.HIGHEST_PRECEDENCE)
public class UploadExceptionHandler {

    private final MediaUploadLimits limits;

    public UploadExceptionHandler(MediaUploadLimits limits) {
        this.limits = limits;
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    @ResponseStatus(HttpStatus.PAYLOAD_TOO_LARGE)
    public FcResult<?> tooLarge() {
        return FcResult.ERROR(HttpStatus.PAYLOAD_TOO_LARGE.value(), "413", limits.ceilingMessage());
    }
}
