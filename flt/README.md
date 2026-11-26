# 跑单（手机端）

企业内部使用的安卓 App，Flutter 编写。Web 构建只用于开发调试，正式交付是 APK。

## 环境

- Flutter 3.27.x
- Android SDK 36（minSdk 23）
- 后端接口与 PC 共用，默认地址在登录页「服务器设置」里改

## 开发

```bash
flutter pub get
flutter run -d chrome      # Web 调试
flutter run -d <device>    # 真机调试
flutter analyze            # 静态检查
```

## 打包

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

产物在 `build/app/outputs/flutter-apk/`，主发 `app-arm64-v8a-release.apk`。
签名与 keystore 由发布流程单独管理，不进仓库。

## 目录

```
lib/
  app/            入口、路由、主题
  core/           配置、网络、存储、权限
  features/       登录、首页、订单、消息、我的
  models/         数据模型
  shared/         共享组件
```

## 约定

- 只做移动宽度，最大 430 逻辑像素，桌面打开居中，不做 rem/vw。
- 列表每页 10 条，下拉刷新，上滑加载。
- 按钮显隐一律走权限，没权限不渲染。
- 内网明文 HTTP，Android 已在 manifest 与 network_security_config 放开。
- token 每天 0 点过期，过期跳登录。
