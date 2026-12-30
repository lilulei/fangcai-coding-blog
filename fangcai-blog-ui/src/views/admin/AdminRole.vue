<template>
  <AdminBasePage>
    <template v-slot:main-content>
      <div class="toolbar">
        <el-button v-if="userCtx.hasAuthCode('role:add')" type="primary" data-test="role-add" @click="openEditor()">新增角色</el-button>
      </div>
      <el-table :data="roles" border size="large" style="width: 100%">
        <el-table-column align="center" prop="id" label="角色ID" width="90"/>
        <el-table-column align="center" prop="name" label="角色名" min-width="140"/>
        <el-table-column align="center" prop="orderNum" label="顺序" width="90"/>
        <el-table-column align="center" prop="menuCount" label="菜单权限" width="110"/>
        <el-table-column align="center" label="状态" width="110">
          <template #default="scope">
            <el-switch
                v-model="scope.row.enabled"
                :disabled="scope.row.id === 1 || !userCtx.hasAuthCode('role:edit')"
                @change="updateStatus(scope.row)"
            />
          </template>
        </el-table-column>
        <el-table-column align="center" prop="updateTime" label="更新时间" min-width="170"/>
        <el-table-column align="center" fixed="right" label="操作" min-width="240">
          <template #default="scope">
            <el-button v-if="userCtx.hasAuthCode('role:edit')" link type="primary"
                       data-test="role-edit" @click="openEditor(scope.row)">编辑</el-button>
            <el-button v-if="userCtx.hasAuthCode('role:edit')" link type="warning"
                       data-test="role-menus" @click="openMenus(scope.row)">配置菜单</el-button>
            <el-button v-if="userCtx.hasAuthCode('role:del') && !scope.row.builtIn" link type="danger"
                       data-test="role-del" @click="remove(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </template>
  </AdminBasePage>

  <el-dialog v-model="editorVisible" :title="form.id ? '编辑角色' : '新增角色'" width="420px"
             :close-on-click-modal="false" data-test="role-editor">
    <el-form label-width="80px">
      <el-form-item label="角色名" required>
        <el-input v-model="form.name" maxlength="32" :disabled="form.id === 1" data-test="role-name"/>
      </el-form-item>
      <el-form-item label="顺序">
        <el-input-number v-model="form.orderNum" :min="0" :max="9999"/>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="editorVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" data-test="role-save" @click="saveRole">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="menuVisible" :title="`配置菜单：${menuRole?.name || ''}`" width="min(720px, 94vw)"
             :close-on-click-modal="false" data-test="role-menu-dialog">
    <el-alert v-if="menuRole?.id === 1" type="info" :closable="false" title="超级管理员固定拥有全部菜单权限。"/>
    <el-checkbox-group v-model="checkedMenus" :disabled="menuRole?.id === 1" class="menu-groups">
      <div v-for="group in menuGroups" :key="group.key" class="menu-group">
        <div class="menu-group-title">{{ group.title }}</div>
        <el-checkbox v-for="item in group.items" :key="item.id" :label="item.id" :value="item.id">
          {{ item.name }}
        </el-checkbox>
      </div>
    </el-checkbox-group>
    <template #footer>
      <el-button @click="menuVisible = false">取消</el-button>
      <el-button v-if="menuRole?.id !== 1" type="primary" :loading="saving" data-test="role-menu-save" @click="saveMenus">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import {computed, onMounted, ref} from 'vue';
import {ElMessage, ElMessageBox} from 'element-plus';
import roleApi from '@/api/roleApi.js';
import {userContextStore} from '@/stores/UserContextStore.js';

const userCtx = userContextStore();
const roles = ref([]);
const editorVisible = ref(false);
const menuVisible = ref(false);
const saving = ref(false);
const form = ref({id: null, name: '', orderNum: 999});
const menuRole = ref(null);
const menus = ref([]);
const checkedMenus = ref([]);

const menuGroups = computed(() => {
  const groups = [];
  const index = new Map();
  for (const item of menus.value) {
    const key = item.routeKey || '其他';
    if (!index.has(key)) {
      const group = {key, title: key, items: []};
      index.set(key, group);
      groups.push(group);
    }
    index.get(key).items.push(item);
  }
  return groups;
});

const loadRoles = async () => {
  roles.value = await roleApi.list() || [];
};

const openEditor = (row) => {
  form.value = row
      ? {id: row.id, name: row.name, orderNum: row.orderNum}
      : {id: null, name: '', orderNum: 999};
  editorVisible.value = true;
};

const saveRole = async () => {
  if (!form.value.name.trim()) {
    ElMessage.error('请填写角色名');
    return;
  }
  saving.value = true;
  try {
    const req = {id: form.value.id, name: form.value.name.trim(), orderNum: form.value.orderNum, enabled: true};
    if (form.value.id) await roleApi.edit(req);
    else await roleApi.add(req);
    ElMessage.success('保存成功');
    editorVisible.value = false;
    await loadRoles();
  } finally {
    saving.value = false;
  }
};

const updateStatus = async (row) => {
  try {
    await roleApi.uptStatus(row.id, row.enabled);
    ElMessage.success(row.enabled ? '角色已启用' : '角色已停用');
  } catch (e) {
    row.enabled = !row.enabled;
  }
};

const openMenus = async (row) => {
  menuRole.value = row;
  menus.value = await roleApi.menuList() || [];
  checkedMenus.value = await roleApi.menus(row.id) || [];
  menuVisible.value = true;
};

const saveMenus = async () => {
  saving.value = true;
  try {
    await roleApi.saveMenus(menuRole.value.id, checkedMenus.value);
    ElMessage.success('菜单权限已保存');
    menuVisible.value = false;
    await loadRoles();
  } finally {
    saving.value = false;
  }
};

const remove = (row) => {
  ElMessageBox.confirm(`确定删除角色「${row.name}」吗？`, '删除确认', {
    confirmButtonText: '删除',
    cancelButtonText: '取消',
    type: 'warning',
  }).then(async () => {
    await roleApi.del(row.id);
    ElMessage.success('角色已删除');
    await loadRoles();
  }).catch(() => {});
};

onMounted(loadRoles);
</script>

<style scoped>
.toolbar {
  display: flex;
  justify-content: flex-end;
  margin-bottom: 12px;
}
.menu-groups {
  display: flex;
  flex-direction: column;
  gap: 12px;
  max-height: 60vh;
  overflow: auto;
}
.menu-group-title {
  font-weight: 600;
  margin-bottom: 6px;
}
</style>
