<template>
  <StudioShell :loading="loading" :error="error" wide @retry="load()">
    <div v-if="data" class="bc-panel">
      <div class="bc-head">
        <h2>海报生成 <span class="bc-muted">在本机浏览器中绘制，内容不会上传</span></h2>
        <el-radio-group :model-value="type" @change="switchType">
          <el-radio-button v-for="(t, k) in TYPES" :key="k" :value="k">{{ t.name }}</el-radio-button>
        </el-radio-group>
      </div>

      <el-empty v-if="missing" :description="missing"/>
      <div v-else class="layout">
        <el-form label-position="top" class="form">
          <el-form-item v-if="sources" :label="type === 'bootcamp' ? '选择训练营' : '选择专栏'">
            <el-select :model-value="sourceId" filterable @change="pick">
              <el-option v-for="s in sources" :key="s.id" :label="s.title" :value="s.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="配色">
            <div class="themes">
              <button v-for="t in THEMES" :key="t.id" type="button" :title="t.name" :aria-label="t.name"
                      :aria-pressed="theme === t.id" :class="{active: theme === t.id}"
                      :style="{background: `linear-gradient(135deg, ${t.from}, ${t.to})`}" @click="theme = t.id"/>
            </div>
          </el-form-item>
          <el-form-item :label="type === 'card' ? '昵称' : '标题'" required>
            <el-input v-model="form.title" maxlength="40"/>
          </el-form-item>
          <el-form-item :label="type === 'card' ? '头衔' : '角标'"><el-input v-model="form.tag" maxlength="16"/></el-form-item>
          <el-form-item :label="type === 'card' ? '简介' : '副标题'">
            <el-input v-model="form.subtitle" type="textarea" :rows="3" maxlength="80" show-word-limit/>
          </el-form-item>
          <el-form-item label="底部文字"><el-input v-model="form.footer" maxlength="24"/></el-form-item>
          <el-form-item v-if="type === 'card'">
            <el-checkbox v-model="showStats">显示学习数据</el-checkbox>
          </el-form-item>
          <el-form-item v-if="type === 'miniapp'" label="小程序码图片">
            <div class="bc-actions">
              <el-button @click="file.click()">{{ image ? '更换图片' : '选择本地图片' }}</el-button>
              <el-button v-if="image" link type="danger" @click="image = null">移除</el-button>
              <input ref="file" type="file" accept="image/png,image/jpeg,image/webp" hidden @change="choose"/>
            </div>
            <div class="bc-muted full">支持 5MB 以内的 PNG、JPG、WebP，仅在本机使用</div>
          </el-form-item>
          <div class="bc-actions">
            <el-button type="primary" :disabled="!form.title.trim()" @click="download">下载 PNG</el-button>
            <el-button @click="reset">恢复默认</el-button>
            <span class="bc-muted">{{ SIZES[type].join(' × ') }}</span>
          </div>
        </el-form>
        <div class="preview">
          <canvas ref="canvas" :class="type" role="img" :aria-label="`${TYPES[type].name}海报预览：${form.title}`"/>
        </div>
      </div>
    </div>
  </StudioShell>
</template>

<script setup>
import {computed, ref, shallowRef, watch} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import communityApi from '@/api/communityApi.js'
import {posterCourses} from '@/api/studioApi.js'
import {countdownText} from '@/views/bootcamp/useBootcamp.js'
import StudioShell from './StudioShell.vue'
import {renderPoster, SIZES, THEMES} from './posterRender.js'
import {useAuthReload, useLoader} from './useStudio.js'

const BRAND = '秋雨coding'
const TYPES = {
  miniapp: {name: '小程序'}, bootcamp: {name: '训练营'}, course: {name: '专栏封面'}, card: {name: '个人名片'},
}
const route = useRoute()
const router = useRouter()
const type = computed(() => Object.hasOwn(TYPES, route.query.type) ? route.query.type : 'miniapp')
const theme = ref('orange')
const sourceId = ref(null)
const form = ref({title: '', tag: '', subtitle: '', footer: ''})
const showStats = ref(true)
const image = shallowRef(null)
const canvas = ref()
const file = ref()

const sources = computed(() => type.value === 'bootcamp' ? data.value.camps : type.value === 'course' ? data.value.courses : null)
const missing = computed(() => sources.value && !sources.value.length
    ? (type.value === 'bootcamp' ? '暂无已发布的训练营，无法生成训练营海报' : '暂无已发布的专栏，无法生成专栏封面') : '')
const source = computed(() => sources.value?.find(s => s.id === sourceId.value))

const cut = (s, n) => (s || '').slice(0, n)
const defaults = () => {
  const s = source.value || {}
  const me = data.value.me
  const d = {
    miniapp: {title: '随时随地学一点', tag: '微信小程序', subtitle: '知识卡片、每日一练和打卡，把碎片时间用起来。', footer: '长按识别小程序码'},
    bootcamp: {title: s.title, tag: '训练营', subtitle: s.summary, footer: '一起来打卡学习'},
    course: {title: s.title, tag: '精品专栏', subtitle: s.summary, footer: BRAND},
    card: {title: me.nickName, tag: me.levelName, subtitle: me.bio || '保持好奇，持续学习。', footer: `加入于 ${(me.createTime || '').slice(0, 10)}`},
  }[type.value]
  return {title: cut(d.title, 40), tag: cut(d.tag, 16), subtitle: cut(d.subtitle, 80), footer: cut(d.footer, 24)}
}
const reset = () => form.value = defaults()
const pick = (id) => {
  sourceId.value = id
  reset()
}
const init = () => {
  if (!data.value) return
  const list = sources.value || []
  pick((list.find(s => String(s.id) === route.query.id) || list[0])?.id ?? null)
}
const switchType = (t) => router.replace({query: {type: t}})

const {data, loading, error, load} = useLoader(async () => {
  const [camps, courses, me] = await Promise.all([bootcampApi.list(), posterCourses(), communityApi.profile()])
  return {camps: camps || [], courses: courses?.records || [], me}
})
watch([data, type, () => route.query.id], init)
useAuthReload(() => load())

const content = computed(() => {
  if (!data.value) return null
  const me = data.value.me
  const s = source.value || {}
  let stats = []
  let exam = ''
  if (type.value === 'bootcamp') {
    stats = [[s.cardCount, '知识卡片'], [s.dailyCardCount, '每日学习'], [s.memberCount, '参与人数']]
    exam = s.examDate ? `${s.examName || '考试'} · ${countdownText(s.examDaysLeft)}` : `每天 ${s.dailyCardCount} 张卡片，稳步前进`
  } else if (type.value === 'card' && showStats.value) {
    stats = [[me.points, '积分'], [me.learnedCards, '学完卡片'], [me.punchDays, '打卡天数']]
  }
  return {...form.value, brand: BRAND, avatar: me.avatarStr, stats, exam, image: image.value}
})
watch([canvas, content, theme], () => {
  if (canvas.value && content.value && !missing.value) renderPoster(canvas.value, type.value, theme.value, content.value)
}, {flush: 'post'})

const choose = (e) => {
  const f = e.target.files[0]
  e.target.value = ''
  if (!f) return
  if (!['image/png', 'image/jpeg', 'image/webp'].includes(f.type)) return ElMessage.warning('请选择 PNG、JPG 或 WebP 图片')
  if (f.size > 5 * 1024 * 1024) return ElMessage.warning('图片不能超过 5MB')
  const url = URL.createObjectURL(f)
  const img = new Image()
  img.onload = () => {
    image.value = img
    URL.revokeObjectURL(url)
  }
  img.onerror = () => {
    URL.revokeObjectURL(url)
    ElMessage.error('图片读取失败，请换一张试试')
  }
  img.src = url
}
const download = () => {
  if (type.value === 'miniapp' && !image.value) ElMessage.warning('尚未添加小程序码，海报中保留了占位框')
  canvas.value.toBlob((blob) => {
    if (!blob) return ElMessage.error('海报生成失败，请重试')
    const a = document.createElement('a')
    a.href = URL.createObjectURL(blob)
    a.download = `${TYPES[type.value].name}-${form.value.title.trim().replace(/[\\/:*?"<>|\s]+/g, '_')}.png`
    a.click()
    setTimeout(() => URL.revokeObjectURL(a.href), 1000)
  }, 'image/png')
}
</script>

<style scoped>
.layout {
  display: grid;
  grid-template-columns: 360px minmax(0, 1fr);
  gap: 24px;
}

.themes {
  display: flex;
  gap: 12px;
}

.themes button {
  width: 32px;
  height: 32px;
  border: 3px solid #fff;
  border-radius: 50%;
  cursor: pointer;
  box-shadow: 0 0 0 1px #dcdfe6;
}

.themes button.active {
  box-shadow: 0 0 0 2px #303133;
}

.full {
  width: 100%;
}

.preview {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 420px;
  padding: 20px;
  border-radius: 10px;
  background: #f4f5f7;
}

canvas {
  width: 100%;
  max-width: 400px;
  height: auto;
  border-radius: 8px;
  box-shadow: 0 8px 24px rgba(0, 0, 0, .12);
}

canvas.course {
  max-width: 720px;
}

@media (max-width: 860px) {
  .layout {
    grid-template-columns: minmax(0, 1fr);
  }
}
</style>
