import {reactive} from 'vue'

export const studyDock = reactive({
  open: false,
  mode: 'learn',
  articleId: null,
  learnCardId: null,
  articleTitle: '',
  projectId: null,
  draft: '',
})

export function openLearnDock({articleId = null, learnCardId = null, articleTitle = ''} = {}) {
  studyDock.open = true
  studyDock.mode = 'learn'
  studyDock.articleId = articleId
  studyDock.learnCardId = learnCardId
  studyDock.articleTitle = articleTitle || ''
}

export function openProjectDock({projectId = null, draft = ''} = {}) {
  studyDock.open = true
  studyDock.mode = 'project'
  if (projectId) studyDock.projectId = projectId
  if (draft) studyDock.draft = draft
}

export function closeStudyDock() {
  studyDock.open = false
}
