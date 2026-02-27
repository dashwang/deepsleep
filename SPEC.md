# DeepSleep - AI Sleep Tracker & Reminder

## 1. Project Overview

| 属性 | 值 |
|------|-----|
| 项目名称 | DeepSleep |
| Bundle ID | com.deepsleep.app |
| iOS 版本 | iOS 16.0+ |
| 设备支持 | iPhone |
| 架构 | MVVM + SwiftUI |

### 产品定位
一款 AI 增强的睡眠追踪应用，通过读取 Apple 健康数据和屏幕使用时间，生成个性化睡眠报告并提醒用户睡觉。

### 核心差异化
1. 屏幕时间 + 睡眠数据结合（竞品不做）
2. LLM 驱动的个性化报告（竞品仅模板建议）
3. 不依赖 Apple Watch，降低使用门槛

---

## 2. UI/UX Specification

### 页面结构

```
TabView
├── Home (首页)
│   ├── 睡眠分数环形图
│   ├── 昨日睡眠数据卡片
│   ├── 今日屏幕时间卡片
│   └── 推荐 bedtime
├── Insights (AI 报告)
│   └── 每日 AI 分析报告
└── Settings (设置)
    ├── 目标 bedtime
    ├── 目标 wake time
    ├── 提醒开关
    ├── 提前提醒时间
    └── 授权管理
```

### 视觉设计

#### 颜色系统
| 名称 | 色值 | 用途 |
|------|------|------|
| Primary | #1A1A2E | 主背景 |
| Secondary | #16213E | 卡片背景 |
| Accent | #7B68EE | 按钮、高亮 |
| Success | #4ECCA3 | 良好指标 |
| Warning | #FF6B6B | 警告（屏幕时间过长） |
| TextPrimary | #FFFFFF | 主文字 |
| TextSecondary | #A0A0B0 | 次要文字 |

#### 字体
| 样式 | 字号 | 字重 |
|------|------|------|
| Title | 28pt | Bold |
| Heading | 20pt | Semibold |
| Body | 16pt | Regular |
| Caption | 12pt | Regular |

#### 间距
- 屏幕边距: 20pt
- 卡片内边距: 16pt
- 元素间距: 12pt
- 卡片圆角: 16pt

### 组件列表

1. **SleepScoreRing** - 环形进度显示睡眠分数 (0-100)
2. **SleepDataCard** - 睡眠数据卡片（时长、入睡/起床时间）
3. **ScreenTimeCard** - 屏幕时间卡片（超过2小时红色警告）
4. **BedtimeCard** - 推荐 bedtime 卡片
5. **AIReportCard** - AI 生成的睡眠报告卡片
6. **SettingsRow** - 通用设置行
7. **TimePickerRow** - 时间选择设置行
8. **PermissionCard** - 权限请求卡片

---

## 3. Functionality Specification

### Phase 1: MVP 功能

| 功能 | 描述 | 优先级 |
|------|------|--------|
| HealthKit 集成 | 读取睡眠数据（睡眠时长、入睡时间） | P0 |
| 屏幕时间监测 | 读取今日屏幕使用时长 | P0 |
| 睡前提醒 | 本地通知提醒睡觉 | P0 |
| 首页展示 | 睡眠分数、屏幕时间、推荐 bedtime | P0 |
| 设置页 | 调整 bedtime / wake time / 通知开关 | P0 |

### Phase 2: AI 增强功能

| 功能 | 描述 | 优先级 |
|------|------|--------|
| 每日 AI 报告 | LLM 生成个性化睡眠分析 | P1 |
| 智能提醒 | 根据屏幕时间动态调整提醒内容 | P1 |
| 睡眠趋势 | 周/月数据可视化 | P2 |
| 自适应 bedtime | 根据近期数据推荐最佳睡眠时间 | P2 |

### 睡眠分数算法

```
score = base_score + duration_bonus + consistency_bonus

base_score = min(duration_hours * 10, 70)  // 7小时=70分
duration_bonus:
  - 7-9小时: +30分
  - 6-7小时: +20分
  - 5-6小时: +10分
  - <5小时: +0分
consistency_bonus: 基于入睡时间波动 (-10 到 +10)
最终分数: 0-100
```

### 提醒机制

1. **基础提醒**: 每天 bedtime 前 X 分钟（默认30分钟）
2. **增强提醒**: 如果今日屏幕时间 > 2小时，提醒内容增加"今天屏幕时间较长，建议早点休息"
3. **自定义**: 用户可调整提醒时间（15/30/45/60分钟）

### 数据处理

| 数据类型 | 存储方式 | 说明 |
|----------|----------|------|
| 用户设置 | UserDefaults | bedtime, wake time, 通知开关等 |
| 健康数据 | HealthKit | 只读，不本地缓存 |
| 屏幕时间 | DeviceActivity | 实时读取 |

### 错误处理

| 场景 | 处理方式 |
|------|----------|
| HealthKit 拒绝 | 显示说明 + 跳转设置链接 |
| 屏幕时间不可用 | 隐藏屏幕时间卡片 |
| 无睡眠数据 | 显示"暂无数据"占位 |
| 通知拒绝 | 改为 App 内弹窗提醒 |

---

## 4. Technical Specification

### 技术栈

- **UI**: SwiftUI
- **架构**: MVVM (@Observable)
- **系统框架**: HealthKit, FamilyControls, DeviceActivity, UserNotifications

### 项目结构

```
DeepSleep/
├── Sources/
│   ├── App/
│   │   └── DeepSleepApp.swift
│   ├── Models/
│   │   ├── SleepData.swift
│   │   └── UserSettings.swift
│   ├── Services/
│   │   ├── HealthKitService.swift
│   │   ├── ScreenTimeService.swift
│   │   └── NotificationService.swift
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift
│   │   ├── InsightsViewModel.swift
│   │   └── SettingsViewModel.swift
│   ├── Views/
│   │   ├── ContentView.swift
│   │   ├── Home/
│   │   │   ├── HomeView.swift
│   │   │   ├── SleepScoreRing.swift
│   │   │   ├── SleepDataCard.swift
│   │   │   ├── ScreenTimeCard.swift
│   │   │   └── BedtimeCard.swift
│   │   ├── Insights/
│   │   │   ├── InsightsView.swift
│   │   │   └── AIReportCard.swift
│   │   └── Settings/
│   │       ├── SettingsView.swift
│   │       └── PermissionCard.swift
│   └── Utilities/
│       ├── Theme.swift
│       └── Extensions.swift
└── Resources/
    ├── Info.plist
    ├── DeepSleep.entitlements
    └── Assets.xcassets/
```

### 权限配置

| 权限 | Info.plist Key | Entitlement |
|------|----------------|-------------|
| HealthKit 读取 | NSHealthShareUsageDescription | com.apple.developer.healthkit |
| HealthKit 写入 | NSHealthUpdateUsageDescription | com.apple.developer.healthkit.access |
| 屏幕时间 | NSFamilyControlsUsageDescription | com.apple.developer.family-controls |

### 依赖

无外部依赖，纯原生实现。

---

## 5. 开发计划

| 阶段 | 工期 | 交付物 |
|------|------|--------|
| Phase 1 | 1-2周 | MVP（数据读取 + 提醒） |
| Phase 2 | 1-2周 | AI 报告功能 |
| 打磨 | 1周 | 优化 UI / 修复 bug |

---

## 6. API 设计 (Phase 2)

### LLM 生成报告 Prompt

```
你是一个专业的睡眠顾问。请根据以下数据生成今日睡眠报告：

昨日睡眠数据：
- 睡眠时长: X小时
- 入睡时间: XX:XX
- 起床时间: XX:XX
- 睡眠分数: XX/100

今日屏幕使用时间: X小时

请生成：
1. 一句话总结昨晚睡眠质量
2. 1-2条具体改进建议
3. 今晚的睡前注意事项

要求：语气亲切、专业，字数控制在100字以内。
```
