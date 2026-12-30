<template>
  <el-select :model-value="modelValue || 0" class="pr-picker" aria-label="选择科目"
             @change="v => $emit('update:modelValue', v || undefined)">
    <el-option label="全部科目" :value="0"/>
    <el-option v-for="c in cates" :key="c.id" :label="c.name" :value="c.id"/>
  </el-select>
</template>

<script setup>
defineProps({modelValue: Number, cates: {type: Array, default: () => []}})
defineEmits(['update:modelValue'])
</script>
