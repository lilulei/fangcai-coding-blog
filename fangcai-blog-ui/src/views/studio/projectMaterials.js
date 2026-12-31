import {thesisApi} from '@/api/studioApi.js'

export const MATERIAL_HINT = '你还没有完善项目素材。建议先维护“我的项目”，后再继续体验学习助手等智能体能力。'
export const NO_PROJECT_FILL = '请直接根据我当前的项目名撰写素材'
export const OPTIMIZE_FILL = `请基于我当前已有的项目素材，进行优化完善，且应遵循如下规则：
1、已有内容中，符合事实依据和项目主题的，你应在保留事实的基础上进行规范化编写；
2、不符合事实的内容，你直接进行删除重写即可。`

export const STUDY_APPLY_FILL = `请问本文章讲解的技术，在我的项目有哪些使用场景？你需要按如下思路详解讲解：
1、当前文章的技术知识图谱总结；
2、基于3个匹配的业务场景 + 技术点，按 SCQA原则详细讲解；`

export const STUDY_KNOWLEDGE_FILL = `对于这个知识点，请你按如下思路深度讲解（注意，若我在后面未提供具体的知识点，你必须直接拒绝回答）：
1、使用生活中的例子，生动形象进行类比，让我理解该技术点；
2、再分别说明该技术解决的问题、适用的业务场景；
3、结合我的项目，匹配上一个最佳的场景，讲解技术的应用过程；
4、最后总结该技术不适用的场景以及理由；
对应的知识点是：`

export const STUDY_CASE_FILL = '输出一道案例模拟题'

export const materialsReady = (projects) => (projects || []).some(p => String(p.summary || '').trim())

export async function loadMaterialsReady() {
  const list = await thesisApi.projects()
  return {ready: materialsReady(list), projects: list}
}

export function projectIdOf(payload) {
  return idOf(payload, 'projectId')
}

export function articleIdOf(payload) {
  return idOf(payload, 'articleId')
}

function idOf(payload, key) {
  if (!payload) return null
  try {
    const ids = typeof payload === 'string' ? JSON.parse(payload) : payload
    const n = Number(ids?.[key])
    return Number.isInteger(n) && n > 0 ? n : null
  } catch {
    return null
  }
}
