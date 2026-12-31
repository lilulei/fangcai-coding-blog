<template>
  <AdminBasePage>
    <template v-slot:main-content>
      <!-- 顶部工具栏 -->
      <div class="toolbar">
        <div class="filter-group">
          <el-input
              style="width: 300px"
              size="large"
              v-model="userQueryReq.username"
              clearable
              placeholder="根据用户名搜索"
              :prefix-icon="Search"
          />
          <el-select v-model="userQueryReq.enabled" placeholder="用户状态" clearable style="width: 120px">
            <el-option label="禁用" :value="false"/>
            <el-option label="正常" :value="true"/>
          </el-select>
          <el-select v-model="userQueryReq.isVip" placeholder="VIP状态" clearable style="width: 120px">
            <el-option label="非VIP" :value="false"/>
            <el-option label="VIP" :value="true"/>
          </el-select>
          <el-button type="primary" icon="Search" @click="loadUsers(1)">搜索</el-button>
          <el-button type="warning" @click="resetSearch">重置</el-button>
        </div>
      </div>

      <el-table :header-row-style="headerRowStyle"
                :row-style="rowStyle"
                :data="users"
                style="width: 100%"
                :border="true"
                size="large">
        <el-table-column fixed align="center" prop="id" label="用户ID" width="80"/>
        <el-table-column align="center" prop="loginName" label="登录名" width="150"/>
        <el-table-column align="center" prop="nickName" label="昵称" width="120"/>
        <el-table-column align="center" label="角色" min-width="160">
          <template #default="scope">
            {{ (scope.row.roleNames || []).join('、') || '未分配' }}
          </template>
        </el-table-column>
        <el-table-column align="center" prop="email" label="邮箱" width="200"/>
        <el-table-column align="center" prop="avatarStr" label="头像文字" width="120"/>
        <el-table-column align="center" prop="createTime" label="创建时间" width="180"/>
        <el-table-column align="center" prop="updateTime" label="更新时间" width="180"/>
        <el-table-column align="center" label="VIP状态" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.isVip ? 'success' : 'info'">
              {{ scope.row.isVip ? 'VIP' : '非VIP' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column align="center" prop="vipEndTime" label="VIP到期时间" width="180"/>
        <el-table-column align="center" label="用户状态" width="100">
          <template #default="scope">
            <el-switch
                v-model="scope.row.enabled"
                :active-value="true"
                :inactive-value="false"
                :active-action-icon="View"
                :inactive-action-icon="Hide"
                @change="updateUserStatus(scope.row.id, scope.row.enabled ? 1 : 0)"
            />
          </template>
        </el-table-column>
        <el-table-column align="center" fixed="right" label="操作" min-width="340">
          <template #default="scope">
            <el-button link type="primary" @click="viewUserDetail(scope.row.id)">查看详情</el-button>
            <el-button v-if="userCtx.hasAuthCode('user:bindBootcamp')" link type="success"
                       data-test="user-bind-bootcamp" @click="openBootcamps(scope.row)">绑定训练营</el-button>
            <el-button v-if="userCtx.hasAuthCode('user:assignRole')" link type="warning"
                       data-test="user-assign-role" @click="openRoles(scope.row)">分配角色</el-button>
            <el-button v-if="userCtx.hasAuthCode('user:resetPassword')" link type="danger"
                       data-test="user-reset-password" @click="openPassword(scope.row)">重置密码</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
          class="pagination-right"
          @current-change="loadUsers"
          @size-change="changeUserPageSize"
          size="large"
          :current-page="userQueryReq.page"
          :page-size="userQueryReq.pageSize"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          :total="totalUsers"
      />
    </template>
  </AdminBasePage>

  <!-- 用户详情对话框 -->
  <el-dialog
      v-model="dialogVisible"
      title="用户详情"
      width="50%"
      :destroy-on-close="true">
    <el-descriptions :column="2" border>
      <el-descriptions-item label="用户ID">{{ selectedUser.id }}</el-descriptions-item>
      <el-descriptions-item label="登录名">{{ selectedUser.loginName }}</el-descriptions-item>
      <el-descriptions-item label="昵称">{{ selectedUser.nickName }}</el-descriptions-item>
      <el-descriptions-item label="邮箱">{{ selectedUser.email }}</el-descriptions-item>
      <el-descriptions-item label="头像文字">{{ selectedUser.avatarStr }}</el-descriptions-item>
      <el-descriptions-item label="创建时间">{{ selectedUser.createTime }}</el-descriptions-item>
      <el-descriptions-item label="更新时间">{{ selectedUser.updateTime }}</el-descriptions-item>
      <el-descriptions-item label="VIP状态">
        <el-tag :type="selectedUser.isVip ? 'success' : 'info'">
          {{ selectedUser.isVip ? 'VIP' : '非VIP' }}
        </el-tag>
      </el-descriptions-item>
      <el-descriptions-item label="VIP到期时间">{{ selectedUser.vipEndTime }}</el-descriptions-item>
      <el-descriptions-item label="用户状态">
        <el-tag :type="selectedUser.enabled ? 'success' : 'danger'">
          {{ selectedUser.enabled ? '正常' : '禁用' }}
        </el-tag>
      </el-descriptions-item>
      <el-descriptions-item label="角色">{{ (selectedUser.roleNames || []).join('、') || '未分配' }}</el-descriptions-item>
    </el-descriptions>
  </el-dialog>

  <el-dialog v-model="bootcampVisible" title="绑定训练营" width="460px" :close-on-click-modal="false" data-test="user-bootcamp-dialog">
    <p class="bind-hint">给 {{ bootcampUser?.loginName }} 开通训练营。勾选后保存即可绑定，取消勾选即取消绑定。</p>
    <el-checkbox-group v-model="selectedBootcampIds">
      <el-checkbox v-for="camp in bootcampOptions" :key="camp.id" :label="camp.id" :value="camp.id">
        {{ camp.title }}
      </el-checkbox>
    </el-checkbox-group>
    <template #footer>
      <el-button @click="bootcampVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" data-test="user-bootcamp-save" @click="saveBootcamps">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="roleVisible" title="分配角色" width="420px" :close-on-click-modal="false" data-test="user-role-dialog">
    <el-checkbox-group v-model="selectedRoleIds">
      <el-checkbox v-for="role in roleOptions" :key="role.id" :label="role.id" :value="role.id" :disabled="!role.enabled">
        {{ role.name }}{{ role.enabled ? '' : '（已停用）' }}
      </el-checkbox>
    </el-checkbox-group>
    <template #footer>
      <el-button @click="roleVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" data-test="user-role-save" @click="saveRoles">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="passwordVisible" title="重置密码" width="420px" :close-on-click-modal="false" data-test="user-password-dialog">
    <el-form label-width="90px">
      <el-form-item label="用户">{{ passwordUser?.loginName }}</el-form-item>
      <el-form-item label="新密码" required>
        <el-input v-model="newPassword" type="password" show-password maxlength="64" data-test="user-password-input"/>
      </el-form-item>
      <el-form-item label="确认密码" required>
        <el-input v-model="confirmPassword" type="password" show-password maxlength="64" data-test="user-password-confirm"/>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="passwordVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" data-test="user-password-save" @click="savePassword">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import {onMounted, ref} from 'vue';
import {ElMessage} from "element-plus";
import {Hide, Search, View} from "@element-plus/icons-vue";
import userApi from "@/api/userApi.js";
import roleApi from "@/api/roleApi.js";
import {userContextStore} from "@/stores/UserContextStore.js";

const userCtx = userContextStore();

const totalUsers = ref(0);

const userQueryReq = ref({
  page: 1,
  pageSize: 10,
  username: '',
  enabled: null,
  isVip: null
});

// 定义响应式数据
const users = ref([]);
const dialogVisible = ref(false);
const selectedUser = ref({});
const roleVisible = ref(false);
const bootcampVisible = ref(false);
const passwordVisible = ref(false);
const saving = ref(false);
const roleOptions = ref([]);
const selectedRoleIds = ref([]);
const roleUser = ref(null);
const bootcampOptions = ref([]);
const selectedBootcampIds = ref([]);
const bootcampUser = ref(null);
const passwordUser = ref(null);
const newPassword = ref('');
const confirmPassword = ref('');
const PWD_REGEX = /^(?=.*[0-9])(?=.*[A-Za-z])(?=.*[^a-zA-Z0-9\s\u4e00-\u9fa5]).{8,}$/;

// 加载用户数据
const loadUsers = async (currentPage = 1) => {
  userQueryReq.value.page = currentPage;
  const pageResult = await userApi.pageUser(userQueryReq.value);
  users.value = pageResult?.records || [];
  totalUsers.value = pageResult?.total || 0;
}

const changeUserPageSize = (pageSize) => {
  userQueryReq.value.pageSize = pageSize;
  loadUsers(1);
};

const resetSearch = () => {
  userQueryReq.value = {
    page: 1,
    pageSize: 10,
    username: '',
    enabled: null,
    isVip: null
  }
  loadUsers(1);
};

// 查看用户详情
const viewUserDetail = (id) => {
  const user = users.value.find(u => u.id === id);
  if (user) {
    selectedUser.value = user;
    dialogVisible.value = true;
  }
}

// 更新用户状态
const updateUserStatus = async (userId, status) => {
  const result = await userApi.uptUserStatus(userId, status);
  if (result) {
    ElMessage.success(status === 1 ? '用户已启用' : '用户已禁用');
  } else {
    ElMessage.error('操作失败');
    // 恢复原状态
    const user = users.value.find(u => u.id === userId);
    if (user) {
      user.enabled = !user.enabled;
    }
  }
}

const openBootcamps = async (row) => {
  bootcampUser.value = row;
  bootcampOptions.value = await userApi.bootcampOptions() || [];
  selectedBootcampIds.value = await userApi.listBootcamps(row.id) || [];
  bootcampVisible.value = true;
}

const saveBootcamps = async () => {
  saving.value = true;
  try {
    await userApi.saveBootcamps(bootcampUser.value.id, selectedBootcampIds.value);
    ElMessage.success('训练营绑定已保存');
    bootcampVisible.value = false;
  } finally {
    saving.value = false;
  }
}

const openRoles = async (row) => {
  roleUser.value = row;
  roleOptions.value = await roleApi.list() || [];
  selectedRoleIds.value = await userApi.listRoles(row.id) || [];
  roleVisible.value = true;
}

const saveRoles = async () => {
  if (!selectedRoleIds.value.length) {
    ElMessage.error('请至少选择一个角色');
    return;
  }
  saving.value = true;
  try {
    await userApi.saveRoles(roleUser.value.id, selectedRoleIds.value);
    ElMessage.success('角色已保存');
    roleVisible.value = false;
    await loadUsers(userQueryReq.value.page);
  } finally {
    saving.value = false;
  }
}

const openPassword = (row) => {
  passwordUser.value = row;
  newPassword.value = '';
  confirmPassword.value = '';
  passwordVisible.value = true;
}

const savePassword = async () => {
  if (!PWD_REGEX.test(newPassword.value)) {
    ElMessage.error('密码需包含字母、数字和特殊字符，且不少于 8 位');
    return;
  }
  if (newPassword.value !== confirmPassword.value) {
    ElMessage.error('两次输入的密码不一致');
    return;
  }
  saving.value = true;
  try {
    await userApi.resetPassword(passwordUser.value.id, newPassword.value);
    ElMessage.success('密码已重置');
    passwordVisible.value = false;
  } finally {
    saving.value = false;
  }
}

onMounted(() => {
  loadUsers();
});

const headerRowStyle = {
  color: '#606266',
  fontWeight: 'bold'
}

const rowStyle = {
  height: '70px'
}
</script>

<style>
.toolbar {
  display: flex;
  align-items: center;
}

.filter-group {
  display: flex;
  gap: 10px;
  align-items: center;
}

.button-group {
  margin-left: auto;
  display: flex;
  gap: 10px;
}

.pagination-right {
  display: flex;
  justify-content: flex-end;
  width: 100%;
  background-color: white;
  margin-top: 20px;
}

.bind-hint {
  margin: 0 0 12px;
  color: #606266;
  line-height: 1.5;
}
</style>