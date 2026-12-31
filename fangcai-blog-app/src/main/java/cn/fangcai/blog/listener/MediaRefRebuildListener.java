package cn.fangcai.blog.listener;

import cn.fangcai.blog.core.service.impl.MediaRefService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.stereotype.Service;

/** 启动后按现有文章正文、文章头图、训练营主图和试题正文补齐文件引用。表尚未创建时跳过。 */
@Service
@Slf4j
@RequiredArgsConstructor
public class MediaRefRebuildListener implements ApplicationListener<ApplicationReadyEvent> {

    private final MediaRefService refs;

    @Override
    public void onApplicationEvent(ApplicationReadyEvent event) {
        try {
            refs.rebuildAll();
        } catch (RuntimeException e) {
            log.warn("未能重建媒体文件引用：{}", e.getMessage());
        }
    }
}
