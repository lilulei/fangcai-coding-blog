<template>
  <button type="button" class="ai-float" data-test="ai-float" @click="$router.push('/ai-chat')">
    <span>AI</span>
    <small>学习智能体</small>
  </button>
</template>

<style scoped>
.ai-float {
  position: fixed;
  right: 24px;
  bottom: 28px;
  z-index: 20;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  padding: 10px 12px;
  border: 0;
  border-radius: 16px;
  background: #409eff;
  color: #fff;
  box-shadow: 0 8px 18px rgba(64, 158, 255, .35);
  cursor: pointer;
}
.ai-float span {
  display: inline-flex;
  width: 28px;
  height: 28px;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: #fff;
  color: #409eff;
  font-weight: 700;
}
.ai-float small { font-size: 11px; }
@media (max-width: 768px) {
  .ai-float { right: 12px; bottom: 16px; }
}
</style>
