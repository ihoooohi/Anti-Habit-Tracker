import { appTasks } from '@ohos/hvigor-ohos-plugin';

export default {
  system: appTasks,
  plugins:[],

  // --- 从这里开始，添加以下所有代码 ---
  app: {
    // 应用的包名，请确保这里的值和你项目实际的包名一致
    // 通常可以在 entry/src/main/module.json5 文件中找到 bundleName
    bundleName: 'com.example.myapplication', // ！！！请将这里替换成你的真实包名 ！！！

    // 签名配置，保持默认即可
    signingConfigs: {
      debug: {
        // 如果需要，可以在这里配置调试签名信息
      },
      release: {
        // 如果需要，可以在这里配置发布签名信息
      }
    },

    // 【关键配置】
    // 定义产品的配置
    products: [
      {
        // 产品名称，保持 'default' 即可
        name: 'default',

        // 【！！！这就是我们要修改的地方！！！】
        // 设置应用兼容的最低 API 版本
        compatibleApiVersion: 8, // 假设你的平板是 API 9 (HarmonyOS 3.1)
        // 如果是 HarmonyOS 4.0，可以写 10
        // 如果是 HarmonyOS 3.0，可以写 8

        // 指定产品使用的签名配置
        signingConfig: 'debug' // 调试时使用 'debug'
      }
    ]
  }
  // --- 添加代码结束 ---
};