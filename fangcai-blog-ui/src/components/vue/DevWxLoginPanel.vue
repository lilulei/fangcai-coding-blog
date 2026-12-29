<template>
  <div class="dev-wx-panel">
    <el-alert type="warning" :closable="false" show-icon
              title="本地开发测试模式：模拟公众号下发验证码，仅限本机使用"/>
    <div class="dev-wx-row">
      <el-input v-model="alias" maxlength="32" placeholder="测试用户标识" aria-label="测试用户标识"
                @keydown.enter="fetchCode"/>
      <el-button :loading="loading" @click="fetchCode">获取测试验证码</el-button>
    </div>
    <p v-if="code" class="dev-wx-code">
      测试验证码：<strong>{{ code }}</strong>，{{ expireSeconds }} 秒内有效，已自动填入
    </p>
  </div>
</template>

<script setup>
import {ref} from 'vue'
import devWxLoginApi from '@/api/devWxLoginApi.js'

const emit = defineEmits(['code'])
const alias = ref('tester')
const code = ref('')
const expireSeconds = ref(60)
const loading = ref(false)

const fetchCode = async () => {
  if (loading.value) return
  loading.value = true
  try {
    const res = await devWxLoginApi.getCode(alias.value.trim())
    code.value = res.wxCode
    expireSeconds.value = res.expireSeconds
    emit('code', res.wxCode)
  } catch (e) {
    // 错误提示由请求拦截器统一展示
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.dev-wx-panel {
  margin-bottom: 16px;
}

.dev-wx-row {
  display: flex;
  gap: 10px;
  margin-top: 14px;
}

.dev-wx-code {
  margin: 12px 0 0;
  font-size: 13px;
  color: #606266;
}

.dev-wx-code strong {
  color: #ff8721;
  font-size: 16px;
}
</style>
