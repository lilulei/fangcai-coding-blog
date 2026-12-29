import {defineConfig} from 'vite'
import vue from '@vitejs/plugin-vue'
import path from 'path' //导入 node.js path

// 本地统一使用 127.0.0.1。Cookie 和 localStorage 按主机名隔离，混用 localhost 会丢失登录态。
const DEV_HOST = '127.0.0.1';
const DEV_PORT = 8173;
const API_TARGET = process.env.FC_API_TARGET || 'http://127.0.0.1:7000';

// 通过 localhost 打开页面时，跳转到 127.0.0.1 的同一地址
const redirectLocalhost = () => ({
    name: 'redirect-localhost',
    apply: 'serve',
    configureServer(server) {
        server.middlewares.use((req, res, next) => {
            const host = req.headers.host || '';
            if (/^localhost(:\d+)?$/i.test(host) && (req.headers.accept || '').includes('text/html')) {
                res.statusCode = 302;
                res.setHeader('Location', `http://${host.replace(/^localhost/i, DEV_HOST)}${req.url}`);
                res.end();
                return;
            }
            next();
        });
    }
});

export default defineConfig(({ mode }) => {
    const isDevelopment = mode === 'development';

    return {
        plugins: [vue(), redirectLocalhost()],
        server: {
            host: DEV_HOST,
            port: DEV_PORT,
            strictPort: true,
            proxy: isDevelopment ? {
                '/api': {
                    target: API_TARGET,
                    // 保留浏览器的 Host，后端据此写入登录 Cookie 的域
                    changeOrigin: false,
                }
            } : {}
        },
        preview: {
            host: DEV_HOST,
        },
        resolve: {
            alias: { // 配置路径别名
                '@': path.resolve(__dirname, 'src')
            }
        }
    }
})
