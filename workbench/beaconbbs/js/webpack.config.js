/**
 * BeaconBBS - Webpack Configuration
 *
 * 为 Flarum 扩展编译 JS 资源。
 * 每个 entry 分别编译 forum.js 和 admin.js。
 *
 * 安装:
 *   cd workbench/beaconbbs
 *   npm install
 *
 * 构建:
 *   npm run build          # 生产构建
 *   npm run dev            # 开发监听
 */

const path = require('path');

module.exports = (env, argv) => {
    const isProduction = argv.mode === 'production';

    return {
        mode: isProduction ? 'production' : 'development',
        devtool: isProduction ? 'source-map' : 'eval-source-map',

        // ---- Forum Entry ----
        entry: {
            'forum': './src/forum/index.js',
            'admin': './src/admin/index.js',
        },

        output: {
            path: path.resolve(__dirname, 'dist'),
            filename: '[name].js',
        },

        module: {
            rules: [
                {
                    test: /\.js$/,
                    exclude: /node_modules/,
                    use: {
                        loader: 'babel-loader',
                        options: {
                            presets: [
                                ['@babel/preset-env', {
                                    targets: '> 0.5%, not dead',
                                    useBuiltIns: 'usage',
                                    corejs: 3,
                                }],
                            ],
                        },
                    },
                },
            ],
        },

        // Flarum 把 app 暴露为全局变量，无需打包
        externals: {
            // '@flarum/core/forum': 'flarum.core.compat',
        },

        // 优化: 在 Flarum 扩展上下文中，默认不拆包
        optimization: {
            minimize: isProduction,
        },

        // 监听配置
        watchOptions: {
            ignored: /node_modules/,
        },
    };
};
