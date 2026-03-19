# 数学画板 MVP 开发文档

> **项目概述**：学生通过拍照上传数学题目，AI 分析后生成数学模型，在聊天界面的画板中展示（仅查看，可放大缩小）

**文档版本**：v1.0
**创建日期**：2025-03-19
**目标**：快速开发 MVP 版本，验证核心流程

---

## 目录

1. [需求概述](#需求概述)
2. [功能范围](#功能范围)
3. [技术方案](#技术方案)
4. [架构设计](#架构设计)
5. [数据结构](#数据结构)
6. [API 接口定义](#api-接口定义)
7. [UI 设计](#ui-设计)
8. [开发任务分解](#开发任务分解)
9. [技术要点](#技术要点)
10. [配置与权限](#配置与权限)
11. [后续迭代计划](#后续迭代计划)

---

## 需求概述

### 核心场景

```
用户操作流程：
┌─────────────────────────────────────────────────────────────────┐
│  1. 学生打开应用 → 进入聊天页面                                  │
│  2. 点击拍照/上传按钮 → 选择题目图片                              │
│  3. 图片发送到 Web 端 → AI 分析                                  │
│  4. Web 返回 MathModel → App 在聊天消息中渲染画板                │
│  5. 学生在画板上查看（放大、缩小）                                │
└─────────────────────────────────────────────────────────────────┘
```

### 数据流向

```
┌─────────┐    图片     ┌─────────┐    MathModel    ┌─────────┐
│ App端   │ ────────→  │ Web端   │ ─────────────→  │ App端   │
│ 聊天    │            │ AI分析  │                  │ 画板渲染│
└─────────┘            └─────────┘                  └─────────┘
     ↑                                                      │
     │                       Base64/Commands                │
     └──────────────────────────────────────────────────────┘
                        桥接通信
```

---

## 功能范围

### MVP 必须实现 (P0)

| 功能 | 说明 |
|------|------|
| ☑ 文本聊天 | 发送消息、接收 AI 回复 |
| ☑ 上传图片 | 支持拍照和从相册选择 |
| ☑ AI 分析图片 | Web 端分析后返回 MathModel |
| ☑ 画板渲染 | 在聊天消息中嵌入 GeoGebra 画板 |
| ☑ 画板交互 | 支持放大、缩小（GeoGebra 原生能力） |

### MVP 暂不实现 (后续迭代)

| 功能 | 优先级 | 说明 |
|------|--------|------|
| 快速/精确切换 | P1 | MVP 默认快速模式 |
| 用户修改描述 | P1 | 后续支持编辑 AI 提示词 |
| 导出功能 | P2 | 导出 GGB/图片 |
| 历史记录切换 | P2 | 多会话管理 |
| 持久化存储 | P2 | 关闭 App 后保存数据 |
| 画板全屏 | P2 | 沉浸式查看 |
| 拍照功能 | P1 | MVP 先做相册选择 |

---

## 技术方案

### MathModel 数据格式（推荐方案）

采用 **MathModel + 命令列表混合方案**：

```typescript
// Web 端返回的数据结构
interface AIResponse {
  text: string          // AI 分析的文字结果
  model: MathModel      // 结构化的数学模型
}

// MathModel 结构（已存在）
interface MathModel {
  version: string
  shapes: GeometryShape[]
  metadata?: ModelMetadata
}

// App 端处理流程
Web返回 MathModel → 转换为 GeoGebra 命令 → 执行渲染 → 保存命令用于快速恢复
```

### 方案优势

- ✅ 数据可读可改，便于后续扩展
- ✅ 存储效率高，支持版本控制
- ✅ 与现有 MathModel 类型完全匹配
- ✅ 错误时可跳过单个图形继续渲染

### WebView 与原生通信

使用现有的 `BridgeService`（View-Only Mode）：

```typescript
// Native → Web: 导入/导出模型
BridgeService.getGGBBase64(webController)
BridgeService.setGGBBase64(webController, base64)

// Web → Native: 画板就绪/错误通知
window.nativeBridge.onReady()
window.nativeBridge.onError(error)
```

---

## 架构设计

### 页面结构

```
项目结构：
├── entry/src/main/ets/
│   ├── pages/
│   │   ├── Chat.ets              // 聊天主页（新建）
│   │   └── Editor.ets            // 独立画板页（保留，暂不用）
│   ├── components/
│   │   ├── chat/
│   │   │   ├── ChatMessage.ets   // 文本消息组件
│   │   │   ├── ChatInput.ets     // 输入框组件
│   │   │   └── CanvasMessage.ets // 画板消息组件（新建）
│   │   └── geometry/
│   │       └── GeoGebraWeb.ets   // GeoGebra 封装组件（已存在）
│   ├── services/
│   │   ├── BridgeService.ets     // WebView 桥接（已存在）
│   │   ├── ChatService.ets       // 聊天服务（新建）
│   │   └── ImageService.ets      // 图片处理（新建）
│   ├── types/
│   │   └── ChatTypes.ets         // 聊天类型定义（新建）
│   └── store/
│       └── ChatStore.ets         // 内存存储（新建）
```

### 组件层次

```
Chat.ets (聊天主页)
├── Column (消息列表)
│   ├── Scroll/List
│   │   ├── ForEach messages
│   │   │   ├── TextMessage      // 文本消息
│   │   │   └── CanvasMessage    // 画板消息
│   │   │       └── GeoGebraWeb  // GeoGebra 组件
│   └── ...
└── ChatInput (输入框)
    ├── TextField
    ├── ImageButton (图片上传)
    └── SendButton
```

---

## 数据结构

### ChatTypes.ets

```typescript
/**
 * 消息角色
 */
export type MessageRole = 'user' | 'assistant'

/**
 * 几何图形类型（引用现有）
 */
import { GeometryShape, MathModel } from '../types/MathModel'

/**
 * 画板数据
 */
export interface CanvasData {
  // 原始模型数据（用于存储和重新生成）
  model: MathModel

  // 渲染命令（用于快速恢复）
  commands: string[]

  // 元数据
  metadata?: {
    generatedAt: number
    userPrompt?: string
  }
}

/**
 * 聊天消息
 */
export interface ChatMessage {
  id: string
  role: MessageRole
  content: string           // 文字内容
  timestamp: number
  imageUri?: string         // 用户上传的图片 URI（仅 user）
  canvasData?: CanvasData   // 画板数据（仅 assistant）
}

/**
 * 聊天会话
 */
export interface ChatSession {
  id: string
  title: string
  messages: ChatMessage[]
  createdAt: number
  updatedAt: number
}
```

---

## API 接口定义

### Web 端接口（待实现）

```typescript
/**
 * 图片分析接口
 * Method: POST
 * Path: /api/analyze-image
 */
interface AnalyzeImageRequest {
  image: string       // Base64 编码的图片
  mode: 'fast'        // MVP 固定为 'fast'
}

interface AnalyzeImageResponse {
  success: boolean
  text: string        // AI 分析结果文字描述
  model: MathModel    // 数学模型数据
  error?: string      // 错误信息
}

// 示例调用
POST /api/analyze-image
Content-Type: application/json

{
  "image": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "mode": "fast"
}

// 成功响应
{
  "success": true,
  "text": "这是一道关于三角形的题目。已知点A(2,3)、点B(-1,1)、点C(3,-2)...",
  "model": {
    "version": "1.0",
    "shapes": [
      { "name": "A", "type": "point", "x": 2, "y": 3 },
      { "name": "B", "type": "point", "x": -1, "y": 1 },
      { "name": "C", "type": "point", "x": 3, "y": -2 },
      { "name": "a", "type": "segment", "startPoint": "B", "endPoint": "C" }
    ]
  }
}
```

### App 端服务接口

```typescript
/**
 * ChatService - 聊天服务
 */
export class ChatService {
  /**
   * 发送文本消息
   */
  static async sendMessage(text: string): Promise<string>

  /**
   * 上传图片并分析
   */
  static async uploadImage(imageUri: string): Promise<AnalyzeImageResponse>

  /**
   * 将 MathModel 转换为 GeoGebra 命令
   */
  static modelToCommands(model: MathModel): string[]
}
```

---

## UI 设计

### Chat.ets 布局

```
┌─────────────────────────────────────────────────────────────┐
│  [返回] 数学助手                                    [设置]   │  ← 顶部栏
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  [用户] 2小时前                                      │   │
│  │  帮我分析这道题目                                    │   │
│  │  [图片缩略图]                                        │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  [助手] 刚刚                                          │   │
│  │  这是一道关于三角形的题目。                           │   │
│  │                                                      │   │
│  │  ┌─────────────────────────────────────────────┐    │   │
│  │  │           GeoGebra 画板                     │    │   │
│  │  │                                             │    │   │
│  │  │           A                                 │    │   │
│  │  │          / \                                │    │   │
│  │  │         /   \                               │    │   │
│  │  │        B-----C                              │    │   │
│  │  │                                             │    │   │
│  │  │  [双指缩放查看细节]                         │    │   │
│  │  └─────────────────────────────────────────────┘    │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
│  (可滚动查看更多消息...)                                     │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│  [输入消息...]                            [📷] [发送 →]    │  ← 输入框
└─────────────────────────────────────────────────────────────┘
```

### CanvasMessage 组件

```typescript
@Component
export struct CanvasMessage {
  @Prop canvasData: CanvasData
  @State isReady: boolean = false
  private webController: webview.WebviewController = new webview.WebviewController()

  build() {
    Column() {
      // 消息头部
      Row() {
        Text('[助手]')
          .fontSize(12)
          .fontColor('#666666')
        Text('刚刚')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ left: 8 })
      }
      .margin({ bottom: 8 })

      // 文字内容
      Text('这是一道关于三角形的题目...')
        .fontSize(14)
        .fontColor('#333333')
        .margin({ bottom: 12 })

      // 画板容器（固定高度）
      Stack() {
        Web({
          src: $rawfile('geogebra/index.html'),
          controller: this.webController
        })
          .width('100%')
          .height(240)
          .nestedScroll({
            scrollForward: NestedScrollMode.FIRST,
            scrollBackward: NestedScrollMode.FIRST
          })
          .javaScriptProxy({
            controller: this.webController,
            object: BridgeService.createBridge(this.webController),
            name: 'nativeBridge',
            methodList: ['onReady', 'onError']
          })

        // 加载指示器
        if (!this.isReady) {
          LoadingProgress().color('#1976d2')
        }
      }
      .borderRadius(8)
      .backgroundColor('#f5f5f5')
      .clip(true)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  aboutToAppear() {
    // 渲染画板
    this.renderCanvas()
  }

  private async renderCanvas() {
    // 等待 WebView 就绪
    await new Promise(resolve => setTimeout(resolve, 500))

    // 执行命令
    for (const cmd of this.canvasData.commands) {
      await BridgeService.evalGGBCommand(this.webController, cmd)
    }

    this.isReady = true
  }
}
```

---

## 开发任务分解

### Phase 1: 基础架构 (2-3小时)

- [ ] 创建 `ChatTypes.ets` - 定义数据类型
- [ ] 创建 `ChatStore.ets` - 内存存储服务
- [ ] 创建 `Chat.ets` - 聊天主页骨架
- [ ] 创建 `TextMessage.ets` - 文本消息组件
- [ ] 创建 `ChatInput.ets` - 输入框组件

### Phase 2: 消息功能 (2-3小时)

- [ ] 实现 `ChatService.sendMessage` - 发送文本消息
- [ ] 实现消息列表渲染
- [ ] 实现消息自动滚动到底部
- [ ] 添加时间戳显示

### Phase 3: 图片功能 (3-4小时)

- [ ] 创建 `ImageService.ets` - 图片处理服务
- [ ] 实现图片选择（相册）
- [ ] 实现图片转 Base64
- [ ] 实现 `ChatService.uploadImage`
- [ ] 添加图片消息显示

### Phase 4: 画板功能 (4-5小时)

- [ ] 创建 `CanvasMessage.ets` - 画板消息组件
- [ ] 实现 `MathModel` 到命令的转换
- [ ] 实现画板渲染逻辑
- [ ] 处理 WebView 生命周期
- [ ] 优化嵌套滚动

### Phase 5: 集成测试 (2-3小时)

- [ ] 端到端流程测试
- [ ] 错误处理
- [ ] 性能优化
- [ ] UI 调整

---

## 技术要点

### 1. 图片上传实现

```typescript
// ImageService.ets
import { picker } from '@kit.CoreFileKit'
import { image } from '@kit.ImageKit'

export class ImageService {
  /**
   * 选择图片（相册）
   */
  static async selectImage(): Promise<string> {
    const photoSelectOptions = new picker.PhotoSelectOptions()
    photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE
    photoSelectOptions.maxSelectNumber = 1

    const photoPicker = new picker.PhotoViewPicker()
    const result = await photoPicker.select(photoSelectOptions)

    if (result.photoUris.length > 0) {
      return result.photoUris[0]
    }
    throw new Error('未选择图片')
  }

  /**
   * 图片转 Base64
   */
  static async imageToBase64(uri: string): Promise<string> {
    const imageSource = image.createImageSource(uri)
    const pixelMap = await imageSource.createPixelMap()
    const packed = await pixelMap.packToArray()
    const base64 = util.Base64Helper.encodeToString(packed.data, util.Base64EncodeType.BASE64)
    return `data:image/jpeg;base64,${base64}`
  }

  /**
   * 压缩图片（可选）
   */
  static async compressImage(uri: string, quality: number = 80): Promise<string> {
    // 实现图片压缩逻辑
    return uri
  }
}
```

### 2. MathModel 转命令

```typescript
// ChatService.ets
export class ChatService {
  /**
   * 将 MathModel 转换为 GeoGebra 命令列表
   */
  static modelToCommands(model: MathModel): string[] {
    const commands: string[] = []

    for (const shape of model.shapes) {
      switch (shape.type) {
        case 'point':
          commands.push(`${shape.name}=(${shape.x},${shape.y})`)
          break
        case 'line':
          commands.push(`${shape.name}=Line((${shape.x1},${shape.y1}),(${shape.x2},${shape.y2}))`)
          break
        case 'segment':
          commands.push(`${shape.name}=Segment((${shape.x1},${shape.y1}),(${shape.x2},${shape.y2}))`)
          break
        case 'circle':
          commands.push(`${shape.name}=Circle((${shape.x},${shape.y}),${shape.radius})`)
          break
        case 'polygon':
          const points = shape.points?.map(p => `(${p.x},${p.y})`).join(',')
          commands.push(`${shape.name}=Polygon(${points})`)
          break
        case 'text':
          commands.push(`Text["${shape.text}",(${shape.x},${shape.y})]`)
          break
      }

      // 设置颜色
      if (shape.color) {
        commands.push(`SetColor(${shape.name},"${shape.color}")`)
      }
    }

    return commands
  }
}
```

### 3. WebView 嵌套滚动

```typescript
Web({
  src: $rawfile('geogebra/index.html'),
  controller: this.webController
})
  .nestedScroll({
    scrollForward: NestedScrollMode.FIRST,    // 向前滚动时 WebView 优先
    scrollBackward: NestedScrollMode.FIRST    // 向后滚动时 WebView 优先
  })
```

### 4. 性能优化

```typescript
// CanvasMessage 组件优化
@Component
export struct CanvasMessage {
  @Prop canvasData: CanvasData
  @State isVisible: boolean = false  // 可见性标记

  build() {
    Column() {
      if (this.isVisible) {
        // 只在可见时渲染 WebView
        Web({ ... })
      }
    }
    .onAppear(() => {
      this.isVisible = true
      this.renderCanvas()
    })
    .onDisappear(() => {
      this.isVisible = false
    })
  }
}
```

---

## 配置与权限

### module.json5

```json5
{
  "module": {
    "requestPermissions": [
      {
        "name": "ohos.permission.INTERNET",
        "reason": "$string:internet_reason",
        "usedScene": {
          "abilities": ["EntryAbility"],
          "when": "always"
        }
      },
      {
        "name": "ohos.permission.READ_IMAGEVIDEO",
        "reason": "$string:read_image_reason",
        "usedScene": {
          "abilities": ["EntryAbility"],
          "when": "inuse"
        }
      }
    ]
  }
}
```

### string.json

```json
{
  "string": [
    {
      "name": "internet_reason",
      "value": "用于与AI服务器通信，分析数学题目"
    },
    {
      "name": "read_image_reason",
      "value": "用于选择题目图片上传分析"
    }
  ]
}
```

---

## 后续迭代计划

### P1 功能（下一版本）

| 功能 | 说明 |
|------|------|
| 快速/精确切换 | 输入框右侧切换开关 |
| 用户修改描述 | 发送前预览 AI 分析结果 |
| 拍照功能 | 直接调用相机 |
| 历史记录切换 | 左滑查看历史会话 |

### P2 功能（后续版本）

| 功能 | 说明 |
|------|------|
| 画板全屏 | 沉浸式查看，只剩缩小按钮 |
| 导出功能 | 导出 GGB/图片/PDF |
| 持久化存储 | 关闭 App 后保存数据 |
| 画板编辑 | 支持用户添加标注 |
| 多端同步 | 云端存储，多设备同步 |

---

## 附录

### 相关文档链接

- [HarmonyOS WebView与原生交互](https://harmonyosdev.csdn.net/69b0d3a954b52172bc6075fb.html)
- [GeoGebra Apps API 文档](https://geogebra.github.io/docs/reference/en/GeoGebra_Apps_API/)
- [HarmonyOS WebView嵌套滚动](https://zhuanlan.zhihu.com/p/1900544830439924625)
- [HarmonyOS Web性能优化](https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-web-develop-optimization)

### 现有代码文件

- `entry/src/main/ets/services/BridgeService.ets` - WebView 桥接服务
- `entry/src/main/ets/components/geometry/GeoGebraWeb.ets` - GeoGebra 组件
- `entry/src/main/ets/types/MathModel.ets` - 数学模型类型
- `entry/src/main/resources/rawfile/geogebra/index.html` - GeoGebra 加载页面

---

**文档结束**

> 本文档包含 MVP 开发的所有细节。如有疑问，请参考项目代码或联系开发团队。
