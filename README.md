# LorrainConstruct (洛兰构)

> AI 驱动的交互式几何教学应用 - 拍照识别几何题 + GeoGebra 交互画板 + AI 对话

## 📋 项目概述

LorrainConstruct 是一个**鸿蒙原生几何教学应用**，结合 AI 图像识别与交互式几何引擎，为学生提供：
- 📸 **拍照识题** - AI 识别几何题目图形
- ✏️ **交互画板** - GeoGebra 嵌入，可拖拽、测量、构造
- 🤖 **AI 助手** - 对话式数学辅导
- 📚 **解题引导** - 分步提示，不直接给答案

## ✨ 核心功能

### 拍照识别
- 摄像头拍摄几何图形
- AI 识别点、线、圆等几何元素
- 自动转换为 GeoGebra 对象

### 交互画板
- GeoGebra WebView 嵌入
- 支持拖拽、测量、构造
- 只读模式（做题时）/ 编辑模式（探索时）

### AI 对话
- 自然语言提问几何问题
- 分步解题引导
- 几何定理引用

## 🏗️ 技术栈

| 技术 | 说明 |
|------|------|
| **HarmonyOS NEXT** | 鸿蒙原生开发 |
| **ArkTS** | 应用开发语言 |
| **ArkUI** | 声明式 UI |
| **GeoGebra** | 几何引擎（WebView） |
| **Node.js + Express** | 后端服务 |
| **TypeScript** | 后端语言 |

## 📁 项目结构

```
LorrainConstruct/
├── entry/                    # 主模块
│   └── src/main/ets/
│       ├── pages/           # 页面
│       ├── components/      # 组件
│       └── services/        # 服务
├── server/                   # 后端服务
│   ├── src/
│   │   ├── routes/         # API 路由
│   │   ├── services/       # 业务逻辑
│   │   └── utils/          # 工具函数
│   └── package.json
└── ARCHITECTURE.md          # 架构文档
```

## 🚀 快速开始

### 环境要求

- **DevEco Studio** 4.0+
- **HarmonyOS SDK** API 9+
- **Node.js** 18+

### 前端（鸿蒙应用）

1. 使用 DevEco Studio 打开项目
2. 安装依赖：`ohpm install`
3. 运行到模拟器或真机

### 后端服务

```bash
cd server
npm install
npm run dev
```

## 🎯 核心设计

### Native-Web Bridge
- `javaScriptProxy` 实现 ArkTS ↔ WebView 双向通信
- 命令模式封装 GeoGebra 操作

### Builder 模式
- `GGBCommandBuilder` 链式构建几何命令
- 类型安全的命令构造

### 工厂模式
- `AIFactory` 创建不同 AI 提供者
- 支持扩展新的 AI 后端

## 📄 License

本项目仅供学术研究使用。

---

<div align="center">
  <sub>📐 AI 驱动的交互式几何教学</sub>
</div>
