package cn.fangcai.blog.config;

import com.baomidou.mybatisplus.core.handlers.MetaObjectHandler;
import org.apache.ibatis.reflection.MetaObject;
import org.springframework.stereotype.Component;

/**
 * 界面新增的内容默认标为「新增」。种子数据和 AI 写入会显式给出来源，这里不覆盖。
 */
@Component
public class DataSourceFillHandler implements MetaObjectHandler {

    @Override
    public void insertFill(MetaObject metaObject) {
        if (!metaObject.hasSetter("dataSource")) {
            return;
        }
        Object current = getFieldValByName("dataSource", metaObject);
        if (current == null || "".equals(current)) {
            setFieldValByName("dataSource", "manual", metaObject);
        }
    }

    @Override
    public void updateFill(MetaObject metaObject) {
        // 编辑不改来源
    }
}
