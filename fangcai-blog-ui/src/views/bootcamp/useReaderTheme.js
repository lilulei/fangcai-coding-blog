import {computed, reactive, watch} from 'vue'

const KEY = 'fangcai-reader-theme'

export const THEME_GROUPS = [
  {key: 'color', label: '配色', options: ['报刊体', '纯净白', '护眼绿', '暗夜色', '科技蓝', '海盐青', '清新绿', '橄榄白', '蓝雪白']},
  {key: 'size', label: '字号', options: ['较小', '标准', '较大', '很大']},
  {key: 'leading', label: '行距', options: ['紧凑', '标准', '宽松']},
  {key: 'width', label: '段宽', options: ['较窄', '标准', '较宽']},
  {key: 'font', label: '字体', options: ['默认', '宋体', '黑体', '楷体']},
]

const DEFAULTS = {color: '报刊体', size: '标准', leading: '标准', width: '标准', font: '默认'}

const COLOR_CLASS = {
  报刊体: 'paper',
  纯净白: 'plain',
  护眼绿: 'eye',
  暗夜色: 'night',
  科技蓝: 'tech',
  海盐青: 'salt',
  清新绿: 'fresh',
  橄榄白: 'olive',
  蓝雪白: 'snow',
}
const SIZE_CLASS = {较小: 'sm', 标准: 'md', 较大: 'lg', 很大: 'xl'}
const LEADING_CLASS = {紧凑: 'tight', 标准: 'normal', 宽松: 'loose'}
const WIDTH_CLASS = {较窄: 'narrow', 标准: 'normal', 较宽: 'wide'}
const FONT_CLASS = {默认: 'sans', 宋体: 'song', 黑体: 'hei', 楷体: 'kai'}

const read = () => {
  try {
    return {...DEFAULTS, ...JSON.parse(localStorage.getItem(KEY) || '{}')}
  } catch {
    return {...DEFAULTS}
  }
}

const state = reactive(typeof localStorage === 'undefined' ? {...DEFAULTS} : read())

watch(state, () => {
  localStorage.setItem(KEY, JSON.stringify({...state}))
}, {deep: true})

export function useReaderTheme() {
  const themeClass = computed(() => [
    'reader-theme',
    `theme-color-${COLOR_CLASS[state.color] || 'paper'}`,
    `theme-size-${SIZE_CLASS[state.size] || 'md'}`,
    `theme-leading-${LEADING_CLASS[state.leading] || 'normal'}`,
    `theme-width-${WIDTH_CLASS[state.width] || 'normal'}`,
    `theme-font-${FONT_CLASS[state.font] || 'sans'}`,
  ])
  const pick = (key, value) => {
    if (THEME_GROUPS.find(g => g.key === key)?.options.includes(value)) state[key] = value
  }
  return {theme: state, themeClass, pick}
}
