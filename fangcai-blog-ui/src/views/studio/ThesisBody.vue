<template>
  <div class="st-stack">
    <section v-if="thesis.project" class="st-box">
      <h4>项目背景：{{ thesis.project.name }}</h4>
      <div v-if="thesis.project.roleName || thesis.project.period" class="cm-meta bc-muted">
        <span v-if="thesis.project.roleName">{{ thesis.project.roleName }}</span>
        <span v-if="thesis.project.period">{{ thesis.project.period }}</span>
      </div>
      <p v-if="thesis.project.summary" class="cm-text">{{ thesis.project.summary }}</p>
    </section>
    <section v-if="thesis.summary" class="st-box">
      <h4>摘要</h4>
      <p class="cm-text">{{ thesis.summary }}</p>
    </section>
    <p class="cm-text body">{{ thesis.content }}</p>
  </div>
</template>

<script setup>
import '@/views/community/community.css'
import './studio.css'

defineProps({thesis: {type: Object, required: true}})
</script>

<style scoped>
.body {
  font-size: 15px;
  line-height: 1.9;
}
</style>
