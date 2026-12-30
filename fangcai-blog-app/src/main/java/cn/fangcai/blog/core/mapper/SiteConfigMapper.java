package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.SiteConfig;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

public interface SiteConfigMapper extends BaseMapper<SiteConfig> {

    @Insert("INSERT INTO site_config (config_key, config_value, operator) VALUES (#{key}, #{value}, #{operator}) "
            + "ON DUPLICATE KEY UPDATE config_value = #{value}, operator = #{operator}")
    int upsert(@Param("key") String key, @Param("value") String value, @Param("operator") Integer operator);
}
