import {reactive, ref} from 'vue'
import {ElMessage, ElMessageBox} from 'element-plus'
import {useLoader} from './useBootcamp.js'

/** 训练营后台列表页共用的增删改查与发布逻辑 */
export function useAdminCrud(api, {label, blank, deleteHint, query: initial = {}}) {
    const query = reactive({page: 1, pageSize: 10, keyword: '', status: null, ...initial})
    const {data, loading, error, load} = useLoader(() => api.page({
        ...query,
        status: query.status === '' || query.status === undefined ? null : query.status,
        bootcampId: query.bootcampId || null,
    }))
    const reload = () => load({keep: true})
    const search = () => {
        query.page = 1
        reload()
    }

    const formRef = ref()
    const visible = ref(false)
    const saving = ref(false)
    const form = ref(blank())

    const open = (row) => {
        form.value = row ? {...row} : blank()
        visible.value = true
        formRef.value?.clearValidate()
    }

    const save = async () => {
        if (saving.value || !(await formRef.value.validate().catch(() => false))) return
        saving.value = true
        try {
            const payload = {...form.value}
            for (const k of Object.keys(payload)) {
                if (payload[k] === undefined || (payload[k] === '' && (k.endsWith('Id') || k.endsWith('Date')))) {
                    payload[k] = null
                }
            }
            if (payload.id) {
                await api.edit(payload)
                ElMessage.success('保存成功')
            } else {
                await api.add(payload)
                ElMessage.success('已创建，发布后前台可见')
            }
            visible.value = false
            reload()
        } catch (e) {
            // 拦截器已提示，保留表单
        } finally {
            saving.value = false
        }
    }

    const toggle = async (row) => {
        const next = row.status === 1 ? 0 : 1
        try {
            await api.status(row.id, next)
            ElMessage.success(next ? '已发布' : '已下线')
            reload()
        } catch (e) {
            // 拦截器已提示
        }
    }

    const remove = async (row) => {
        try {
            await ElMessageBox.confirm(`确定删除${label}「${row.title}」吗？${deleteHint}`, '删除确认',
                {type: 'warning', confirmButtonText: '删除', cancelButtonText: '取消'})
            await api.remove(row.id)
            ElMessage.success('已删除')
            if (data.value.records.length === 1 && query.page > 1) query.page--
            reload()
        } catch (e) {
            // 取消或请求失败
        }
    }

    return {query, data, loading, error, reload, search, formRef, visible, saving, form, open, save, toggle, remove}
}

export const required = (message) => [{required: true, whitespace: true, message, trigger: 'blur'}]
