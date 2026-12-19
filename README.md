# Aurora Flow

一个用 SwiftUI 手写的沉浸式音乐 App 界面概念：极光流体背景、64 段径向频谱球、旋转光环、玻璃拟态播放队列，全部动画由时间函数驱动，可暂停。

- 平台：iOS 17.0+
- UI：纯 SwiftUI（TimelineView + Canvas + AngularGradient / RadialGradient），无第三方依赖
- 工程生成：XcodeGen（`project.yml`）
- CI：GitHub Actions `macos-15`，自动生成工程 → 编译 → 启动 iOS 模拟器 → 截图 & 录屏

## 本地（macOS）运行

```bash
brew install xcodegen
xcodegen generate
open AuroraFlow.xcodeproj
```

## 交互

- 播放/暂停按钮：暂停后所有动画冻结
- 上一首 / 下一首：切换曲目，标题与进度条带过渡动画
- 队列卡片：点选切换当前曲目
