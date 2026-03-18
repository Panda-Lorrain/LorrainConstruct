# LorrainConstruct - 交互式几何教学应用

## 一、项目概述

### 1.1 项目定位
面向中学生的几何图形解题辅助工具，通过 AI 识别 + GeoGebra 交互式画板，提供沉浸式的数学学习体验。

### 1.2 核心功能
- **AI 对话**：与 AI 助手进行数学题目问答
- **拍照识别**：上传题目图片，AI 识别并生成交互式图形
- **交互画板**：基于 GeoGebra 的几何图形编辑，支持拖动点实时更新
- **导出分享**：导出 HTML/GGB 文件，方便分享和复习

---

## 二、技术架构

### 2.1 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| 操作系统 | HarmonyOS NEXT (API 12+) | 鸿蒙原生应用 |
| 开发语言 | ArkTS | TypeScript 超集 |
| UI 框架 | ArkUI | 声明式 UI |
| 几何引擎 | GeoGebra (WebView) | 交互式几何绑定 |
| AI 服务 | HTTP API | 图像识别 + 对话 |

### 2.2 架构图

```
┌─────────────────────────────────────────────────────────────┐
│                     LorrainConstruct                        │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────┐   │
│  │                    Pages 层                          │   │
│  │  ┌─────────────────────────────────────────────────┐│   │
│  │  │                 Index.ets                       ││   │
│  │  │  ┌────────────┐  ┌──────────────────────────┐  ││   │
│  │  │  │  聊天区域  │  │    GeoGebra 画板区域     │  ││   │
│  │  │  │            │  │    (WebView 组件)        │  ││   │
│  │  │  └────────────┘  └──────────────────────────┘  ││   │
│  │  └─────────────────────────────────────────────────┘│   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   │
│  │  Components   │  │   Services    │  │    Models     │   │
│  │  ├─ chat/     │  │  ├─ AI        │  │  ├─ ChatMsg   │   │
│  │  ├─ geometry/ │  │  ├─ Bridge    │  │  └─ GeoShape  │   │
│  │  └─ common/   │  │  └─ File      │  │               │   │
│  └───────────────┘  └───────────────┘  └───────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 三、目录结构

```
LorrainConstruct/
├── entry/src/main/
│   ├── ets/
│   │   ├── entryability/
│   │   │   └── EntryAbility.ets        # 应用入口
│   │   │
│   │   ├── pages/
│   │   │   └── Index.ets               # 主页面（聊天+画板）
│   │   │
│   │   ├── components/
│   │   │   ├── chat/                   # 聊天组件
│   │   │   │   ├── ChatMessage.ets     # 消息气泡
│   │   │   │   ├── ChatInput.ets       # 输入框
│   │   │   │   └── MessageList.ets     # 消息列表
│   │   │   │
│   │   │   ├── geometry/               # 几何画板组件
│   │   │   │   ├── GeoGebraWeb.ets     # GeoGebra WebView
│   │   │   │   ├── ToolPanel.ets       # 工具面板
│   │   │   │   └── ExportPanel.ets     # 导出面板
│   │   │   │
│   │   │   └── common/                 # 通用组件
│   │   │       ├── Header.ets          # 顶部栏
│   │   │       └── Loading.ets         # 加载指示器
│   │   │
│   │   ├── services/
│   │   │   ├── AIService.ets           # AI 服务（识别+对话）
│   │   │   ├── BridgeService.ets       # 原生-JS 桥接服务
│   │   │   └── FileService.ets         # 文件导出服务
│   │   │
│   │   ├── models/
│   │   │   ├── ChatMessage.ets         # 聊天消息模型
│   │   │   ├── GeometryShape.ets       # 几何图形模型
│   │   │   └── index.ets               # 统一导出
│   │   │
│   │   ├── constants/
│   │   │   ├── AppConstants.ets        # 应用常量
│   │   │   ├── ColorConstants.ets      # 颜色常量
│   │   │   └── index.ets               # 统一导出
│   │   │
│   │   └── types/
│   │       ├── Coords.ets              # 坐标类型
│   │       └── index.ets               # 统一导出
│   │
│   └── resources/
│       ├── base/                       # 基础资源
│       └── rawfile/
│           └── geogebra/               # GeoGebra 离线资源
│               ├── index.html          # 入口页面
│               └── web3d/              # GeoGebra WASM
│
├── build-profile.json5                 # 构建配置
├── oh-package.json5                    # 依赖配置
└── ARCHITECTURE.md                     # 本文档
```

---

## 四、核心模块设计

### 4.1 GeoGebraWebView 组件

核心组件，封装 GeoGebra 的 WebView 交互。

```typescript
@Component
struct GeoGebraWeb {
  controller: webview.WebviewController

  // 公开方法
  addPoint(name: string, x: number, y: number): void
  addLine(name: string, p1: string, p2: string): void
  addCircle(name: string, center: string, radius: number): void
  evalCommand(cmd: string): void
  exportGGB(): Promise<string>
  exportHTML(): Promise<string>
  clearAll(): void

  // 回调
  onShapeChange?: (shapes: GeometryShape[]) => void
}
```

### 4.2 AIService 服务

提供 AI 能力的服务层。

```typescript
class AIService {
  // 图像识别 → GeoGebra 命令
  static async recognizeImage(imageUri: string): Promise<string[]>

  // 数学对话
  static async chat(message: string, context?: ChatContext): Promise<string>
}
```

### 4.3 BridgeService 服务

原生与 WebView 的通信桥接。

```typescript
class BridgeService {
  // 注册原生方法供 JS 调用
  static registerMethods(webController: WebviewController): void

  // 调用 JS 方法
  static async callJS(webController: WebviewController, method: string, args: any): Promise<any>
}
```

---

## 五、数据模型

### 5.1 ChatMessage

```typescript
interface ChatMessage {
  id: string
  content: string
  isUser: boolean
  timestamp: number
  imageUri?: string           // 附带图片
  geometryCommands?: string[] // AI 生成的几何命令
}
```

### 5.2 GeometryShape

```typescript
interface GeometryShape {
  name: string
  type: 'point' | 'line' | 'circle' | 'polygon' | 'arc'
  // GeoGebra 对象数据
  ggbData: Record<string, any>
}
```

---

## 六、用户流程

### 6.1 拍照识别流程

```
┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐
│ 拍照/选图 │───►│ AI 识别  │───►│生成GGB命令│───►│画板渲染 │
└─────────┘    └─────────┘    └─────────┘    └─────────┘
                                                  │
                                                  ▼
                                            ┌─────────┐
                                            │ 用户交互 │
                                            │ 拖动编辑 │
                                            └─────────┘
```

### 6.2 对话流程

```
┌─────────┐    ┌─────────┐    ┌─────────┐
│ 输入问题 │───►│ AI 解答  │───►│ 可选:生成图形│
└─────────┘    └─────────┘    └─────────┘
```

---

## 七、GeoGebra 命令参考

### 7.1 常用命令

| 命令 | 示例 | 说明 |
|------|------|------|
| 点 | `A = (2, 3)` | 创建坐标点 |
| 线段 | `s = Segment(A, B)` | 连接两点 |
| 直线 | `l = Line(A, B)` | 过两点直线 |
| 圆 | `c = Circle(A, 3)` | 圆心+半径 |
| 圆过三点 | `c = Circle(A, B, C)` | 三点定圆 |
| 交点 | `D = Intersection(l, c)` | 两对象交点 |
| 中点 | `M = Midpoint(A, B)` | 两点中点 |
| 垂线 | `p = PerpendicularLine(A, l)` | 过点垂线 |
| 平行线 | `p = Parallel(A, l)` | 过点平行线 |

### 7.2 命令注入示例

```typescript
// 从 AI 识别结果注入命令
const commands = [
  'A = (0, 0)',
  'B = (5, 0)',
  'C = (2, 4)',
  't = Polygon(A, B, C)'
];

commands.forEach(cmd => {
  webController.runJavaScript(`ggbApplet.evalCommand('${cmd}');`);
});
```

---

## 八、开发路线图

### Phase 1：基础框架
- [x] 项目结构搭建
- [ ] GeoGebra WebView 组件
- [ ] 原生-JS 桥接

### Phase 2：聊天功能
- [ ] 聊天 UI 组件
- [ ] AI 对话接入
- [ ] 图片上传

### Phase 3：几何功能
- [ ] AI 图像识别
- [ ] 命令注入画板
- [ ] 图形交互

### Phase 4：导出功能
- [ ] 导出 HTML
- [ ] 导出 GGB
- [ ] 分享功能

---

## 九、开发规范

### 9.1 命名规范

| 类型 | 规范 | 示例 |
|------|------|------|
| 组件 | PascalCase | `ChatMessage`, `GeoGebraWeb` |
| 方法 | camelCase | `addPoint()`, `evalCommand()` |
| 变量 | camelCase | `currentTool`, `chatMessages` |
| 常量 | UPPER_SNAKE | `MAX_FILE_SIZE`, `API_URL` |
| 类型 | PascalCase | `ChatMessage`, `GeometryShape` |

### 9.2 文件规范

```typescript
// 1. 导入语句
import { xxx } from 'xxx'

// 2. 类型/接口定义
interface Foo { ... }

// 3. 常量定义
const MAX_COUNT = 100

// 4. 组件/类定义
@Component
struct MyComponent {
  // 状态
  @State value: number = 0

  // build 方法
  build() { ... }

  // @Builder 方法
  @Builder someBuilder() { ... }

  // 私有方法
  private handleClick() { ... }
}
```

---

## 十、注意事项

### 10.1 性能优化
- WebView 按需加载
- 图像压缩后上传
- 命令批量注入

### 10.2 用户体验
- 加载状态反馈
- 操作可撤销
- 离线资源打包

### 10.3 安全考虑
- API Key 不硬编码
- WebView 限制 JS 权限
- 用户数据加密存储
