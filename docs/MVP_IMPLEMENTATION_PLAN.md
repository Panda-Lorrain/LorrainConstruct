# 数学画板 MVP 实现计划

> **项目目标**: 学生通过拍照上传数学题目，AI 分析后生成数学模型，在聊天界面的画板中展示（仅查看，可放大缩小）

**文档版本**: v1.0
**创建日期**: 2025-03-19
**预计开发时间**: 9-13 小时

---

## 目录

1. [需求概述](#需求概述)
2. [现有代码分析](#现有代码分析)
3. [实现阶段](#实现阶段)
4. [风险评估](#风险评估)
5. [文件变更清单](#文件变更清单)

---

## 需求概述

### 核心用户流程

```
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

### MVP 必须实现 (P0)

| 功能 | 说明 |
|------|------|
| ☑ 文本聊天 | 发送消息、接收 AI 回复 |
| ☑ 上传图片 | 支持拍照和从相册选择 |
| ☑ AI 分析图片 | Web 端分析后返回 MathModel |
| ☑ 画板渲染 | 在聊天消息中嵌入 GeoGebra 画板 |
| ☑ 画板交互 | 支持放大、缩小（GeoGebra 原生能力） |

---

## 现有代码分析

### ✅ 已实现的功能

| 文件 | 功能 | 状态 |
|------|------|------|
| `pages/Index.ets` | 聊天主页面骨架 | ✅ 已有 |
| `models/ChatMessage.ets` | 聊天消息模型定义 | ✅ 已有 |
| `components/chat/ChatMessage.ets` | 消息气泡组件 | ✅ 已有 |
| `components/chat/ChatInput.ets` | 输入框组件 | ✅ 已有 |
| `services/AIService.ets` | AI 服务骨架 | ⚠️ 需完善 |
| `services/BridgeService.ets` | WebView 桥接服务 | ✅ 已有 |
| `components/geometry/GeoGebraWeb.ets` | GeoGebra 组件封装 | ✅ 已有 |
| `types/MathModel.ets` | 数学模型类型定义 | ✅ 已有 |

### ❌ 需要实现的功能

| 功能 | 对应文件 | 优先级 |
|------|----------|--------|
| 图片选择器 | `services/ImageService.ets` (新建) | P0 |
| 图片转 Base64 | `services/AIService.ets` | P0 |
| Web API 调用 | `services/AIService.ets` | P0 |
| MathModel 转命令 | `services/MathModelService.ets` | P0 |
| 画板渲染逻辑 | `components/chat/ChatMessage.ets` | P0 |
| 权限配置 | `module.json5` | P0 |

---

## 实现阶段

### Phase 1: 图片处理 (2-3 小时)

#### 目标
实现图片选择和 Base64 转换功能

#### 需要创建/修改的文件

**新建: `entry/src/main/ets/services/ImageService.ets`**

```typescript
/**
 * 图片处理服务
 */
import { picker } from '@kit.CoreFileKit'
import { image } from '@kit.ImageKit'
import { fileIo as fs } from '@kit.CoreFileKit'
import { util } from '@kit.ArkTS'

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
    // 打开文件
    const file = fs.openSync(uri, fs.OpenMode.READ_ONLY)

    try {
      // 获取文件大小
      const stat = await fs.stat(uri)
      const buffer = new ArrayBuffer(stat.size)

      // 读取文件
      await fs.read(file.fd, buffer)

      // 转换为 Base64
      const base64 = util.Base64Helper.encodeToString(
        new Uint8Array(buffer),
        util.Base64EncodeType.BASE64
      )

      return `data:image/jpeg;base64,${base64}`
    } finally {
      fs.closeSync(file)
    }
  }

  /**
   * 压缩图片（可选）
   */
  static async compressImage(uri: string, quality: number = 80): Promise<string> {
    const imageSource = image.createImageSource(uri)
    const pixelMap = await imageSource.createPixelMap()

    // 创建压缩选项
    const packOpts: image.PackingOption = {
      format: 'image/jpeg',
      quality: quality
    }

    // 打包为压缩后的数据
    const packed = await pixelMap.packToFile(uri, packOpts)
    return uri
  }
}
```

**修改: `entry/src/main/ets/services/AIService.ets`**

```typescript
/**
 * 完善 readImageAsBase64 方法
 */
private static async readImageAsBase64(imageUri: string): Promise<string> {
  // 如果已经是 base64，直接返回
  if (imageUri.startsWith('data:')) {
    return imageUri
  }

  // 使用 ImageService 转换
  const { ImageService } = await import('./ImageService')
  return await ImageService.imageToBase64(imageUri)
}

/**
 * 分析图片并返回数学模型
 */
static async analyzeImage(imageUri: string): Promise<{
  text: string
  model: MathModel
}> {
  const httpRequest = http.createHttp()

  try {
    // 转换为 Base64
    const imageBase64 = await this.readImageAsBase64(imageUri)

    const response = await httpRequest.request(
      `${AIService.config.baseUrl}/api/analyze-image`,
      {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${AIService.config.apiKey}`
        },
        extraData: JSON.stringify({
          image: imageBase64,
          mode: 'fast'
        }),
        connectTimeout: AIService.config.timeout,
        readTimeout: AIService.config.timeout
      }
    )

    if (response.responseCode === 200) {
      const result = JSON.parse(response.result as string)
      return {
        text: result.text || '',
        model: result.model as MathModel
      }
    } else {
      throw new Error(`分析失败: ${response.responseCode}`)
    }
  } finally {
    httpRequest.destroy()
  }
}
```

**修改: `entry/src/main/ets/pages/Index.ets`**

```typescript
/**
 * 选择图片
 */
private async handlePickImage(): Promise<void> {
  try {
    // 使用 ImageService 选择图片
    const { ImageService } = await import('../services/ImageService')
    const imageUri = await ImageService.selectImage()

    // 添加用户消息（包含图片）
    const userMsg = createUserMessage('请帮我分析这道题目', imageUri)
    this.chatMessages.push(userMsg)
    this.scrollToBottom()

    // 显示加载状态
    this.isAILoading = true

    // 调用 AI 分析
    const result = await AIService.analyzeImage(imageUri)

    // 添加 AI 回复消息
    const aiMsg = createGeometryMessage(result.text)
    aiMsg.geometryCommands = result.model ? await this.convertModelToCommands(result.model) : []
    this.chatMessages.push(aiMsg)
    this.scrollToBottom()

  } catch (error) {
    console.error('图片处理失败:', error)
    const errorMsg = createAIMessage('抱歉，图片处理失败，请重试。')
    this.chatMessages.push(errorMsg)
    this.scrollToBottom()
  } finally {
    this.isAILoading = false
  }
}
```

#### 风险
- **MEDIUM**: 图片过大导致内存问题 → 添加压缩功能
- **LOW**: 用户拒绝权限 → 友好提示

---

### Phase 2: MathModel 转命令 (1-2 小时)

#### 目标
将 `MathModel` 数据结构转换为 GeoGebra 可执行的命令列表

#### 需要修改的文件

**修改: `entry/src/main/ets/services/MathModelService.ets`**

```typescript
/**
 * 将 MathModel 转换为 GeoGebra 命令列表
 */
static modelToCommands(model: MathModel): string[] {
  const commands: string[] = []

  for (const shape of model.shapes) {
    const shapeCommands = this.shapeToCommands(shape)
    commands.push(...shapeCommands)
  }

  return commands
}

/**
 * 将单个图形转换为命令
 */
private static shapeToCommands(shape: GeometryShape): string[] {
  const commands: string[] = []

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
      if (shape.points && shape.points.length > 0) {
        const pointsStr = shape.points
          .map(p => `(${p.x},${p.y})`)
          .join(',')
        commands.push(`${shape.name}=Polygon(${pointsStr})`)
      }
      break

    case 'text':
      if (shape.text) {
        commands.push(`Text["${shape.text}",(${shape.x},${shape.y})]`)
      }
      break
  }

  // 设置可见性
  if (shape.visible !== undefined && !shape.visible) {
    commands.push(`ShowObject(${shape.name},false)`)
  }

  // 设置颜色
  if (shape.color) {
    commands.push(`SetColor(${shape.name},"${shape.color}")`)
  }

  return commands
}
```

#### 风险
- **LOW**: 命令语法错误 → GeoGebra 会忽略无效命令

---

### Phase 3: 画板渲染 (2-3 小时)

#### 目标
在聊天消息中正确渲染带有数据的 GeoGebra 画板

#### 需要修改的文件

**修改: `entry/src/main/ets/components/chat/ChatMessage.ets`**

```typescript
@Builder GeometryBoard() {
  Stack() {
    Column() {
      GeoGebraWeb({
        config: {
          showToolBar: false,
          showAlgebraInput: false,
          language: 'zh'
        },
        initialCommands: this.message.geometryCommands || [],
        onReady: () => {
          console.info('画板就绪')
        },
        onError: (error) => {
          console.error('画板错误:', error)
        }
      })
    }
    .width('100%')
    .height(300)
    .backgroundColor('#1a1a2e')
    .borderRadius(12)
    .clip(true)

    // 加载指示器
    if (this.message.status === 'pending') {
      LoadingProgress()
        .width(40)
        .height(40)
        .color('#FFFFFF')
    }
  }
  .width('100%')
}
```

**修改: `entry/src/main/ets/components/geometry/GeoGebraWeb.ets`**

添加 `initialCommands` 属性支持：

```typescript
@Component
export struct GeoGebraWeb {
  @Prop initialCommands: string[] = []
  @State isReady: boolean = false

  // ... 现有代码 ...

  /**
   * WebView 加载完成后执行初始命令
   */
  private async executeInitialCommands() {
    if (!this.isReady || this.initialCommands.length === 0) {
      return
    }

    // 批量执行命令
    for (const cmd of this.initialCommands) {
      await this.evalCommand(cmd)
      // 添加小延迟避免过快
      await new Promise(resolve => setTimeout(resolve, 50))
    }
  }

  aboutToAppear() {
    // 现有的初始化代码...
    // 确保在 WebView ready 后执行命令
  }
}
```

#### 风险
- **MEDIUM**: WebView 就绪时序问题 → 添加延迟和回调
- **LOW**: 命令执行失败 → 添加错误处理

---

### Phase 4: API 集成与错误处理 (2 小时)

#### 目标
完善 Web API 调用，添加全面的错误处理

#### 需要修改的文件

**修改: `entry/src/main/ets/services/AIService.ets`**

添加 Mock 模式（用于开发测试）：

```typescript
/**
 * 是否启用 Mock 模式
 */
private static mockMode: boolean = false

/**
 * 启用 Mock 模式（用于开发测试）
 */
static enableMockMode(enabled: boolean = true): void {
  AIService.mockMode = enabled
}

/**
 * Mock 分析结果
 */
private static getMockAnalysis() {
  return {
    text: '这是一道关于三角形的题目。已知点A(2,3)、点B(-1,1)、点C(3,-2)，求三角形ABC的面积。',
    model: {
      version: '1.0',
      shapes: [
        { name: 'A', type: 'point', x: 2, y: 3, color: '#FF0000' },
        { name: 'B', type: 'point', x: -1, y: 1, color: '#00FF00' },
        { name: 'C', type: 'point', x: 3, y: -2, color: '#0000FF' },
        { name: 'a', type: 'segment', x1: -1, y1: 1, x2: 3, y2: -2, color: '#000000' }
      ]
    } as MathModel
  }
}

/**
 * 分析图片（带 Mock 支持）
 */
static async analyzeImage(imageUri: string): Promise<{
  text: string
  model: MathModel
}> {
  // Mock 模式
  if (AIService.mockMode) {
    await new Promise(resolve => setTimeout(resolve, 1500)) // 模拟延迟
    return AIService.getMockAnalysis()
  }

  // 真实 API 调用
  // ... 现有代码 ...
}
```

#### 风险
- **HIGH**: Web API 未就绪 → Mock 模式作为回退
- **MEDIUM**: 网络超时 → 添加超时处理和重试

---

### Phase 5: 权限配置 (30 分钟)

#### 目标
配置应用所需权限

#### 需要修改的文件

**修改: `entry/src/main/module.json5`**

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

**修改: `entry/src/main/resources/base/element/string.json`**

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

#### 风险
- **LOW**: 标准配置操作

---

### Phase 6: 端到端测试与优化 (1-2 小时)

#### 测试清单

| 测试项 | 预期结果 |
|--------|----------|
| 选择图片上传 | 图片显示在聊天中 |
| AI 分析响应 | 返回文字 + MathModel |
| 画板渲染 | 图形正确显示 |
| 画板缩放 | 双指缩放可用 |
| 网络错误 | 显示友好错误提示 |
| 图片过大 | 自动压缩 |

#### 性能优化

```typescript
// 1. 懒加载画板（仅在可见时渲染）
@Component
export struct ChatMessageBubble {
  @State isVisible: boolean = false

  build() {
    Column() {
      if (this.isVisible && this.message.type === 'geometry') {
        this.GeometryBoard()
      }
    }
    .onAppear(() => {
      this.isVisible = true
    })
    .onDisappear(() => {
      this.isVisible = false
    })
  }
}

// 2. 图片压缩
// 在选择图片后自动压缩
const compressedUri = await ImageService.compressImage(imageUri, 70)
```

---

## 风险评估

| 风险 | 严重性 | 缓解措施 |
|------|--------|----------|
| Web API 未就绪 | HIGH | 实现 Mock 模式用于开发 |
| 图片过大导致内存问题 | MEDIUM | 添加图片压缩 |
| WebView 时序问题 | MEDIUM | 添加延迟和回调机制 |
| 多画板内存泄漏 | MEDIUM | 实现懒加载和清理 |
| 用户拒绝权限 | LOW | 友好提示，允许重试 |

---

## 文件变更清单

### 新建文件

| 文件路径 | 说明 |
|----------|------|
| `entry/src/main/ets/services/ImageService.ets` | 图片处理服务 |

### 修改文件

| 文件路径 | 主要修改 |
|----------|----------|
| `services/AIService.ets` | 添加 `analyzeImage` 方法，完善 Base64 转换 |
| `services/MathModelService.ets` | 添加 `modelToCommands` 方法 |
| `components/chat/ChatMessage.ets` | 完善画板渲染逻辑 |
| `components/geometry/GeoGebraWeb.ets` | 添加 `initialCommands` 属性 |
| `pages/Index.ets` | 实现 `handlePickImage` 和 `handleCamera` |
| `module.json5` | 添加权限配置 |
| `resources/base/element/string.json` | 添加权限说明文案 |

---

## 开发时间估算

| 阶段 | 预计时间 | 复杂度 |
|------|----------|--------|
| Phase 1: 图片处理 | 2-3 小时 | 中等 |
| Phase 2: 命令转换 | 1-2 小时 | 低 |
| Phase 3: 画板渲染 | 2-3 小时 | 中等 |
| Phase 4: API 集成 | 2 小时 | 中等 |
| Phase 5: 权限配置 | 30 分钟 | 低 |
| Phase 6: 测试优化 | 1-2 小时 | 低 |
| **总计** | **9-13 小时** | **中等** |

---

## 关键依赖

1. **Web API**: `/api/analyze-image` 端点
   - 请求格式: `{ image: base64, mode: 'fast' }`
   - 响应格式: `{ success: boolean, text: string, model: MathModel, error?: string }`

2. **GeoGebra HTML**: `rawfile/geogebra/index.html`
   - 必须正确加载 GeoGebra 应用

3. **网络权限**: `ohos.permission.INTERNET`
   - 用于调用 Web API

---

## API 接口参考

### 图片分析接口

```typescript
// POST /api/analyze-image
// Request
{
  "image": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "mode": "fast"
}

// Response (Success)
{
  "success": true,
  "text": "这是一道关于三角形的题目...",
  "model": {
    "version": "1.0",
    "shapes": [
      { "name": "A", "type": "point", "x": 2, "y": 3 },
      { "name": "B", "type": "point", "x": -1, "y": 1 },
      { "name": "C", "type": "point", "x": 3, "y": -2 },
      { "name": "a", "type": "segment", "x1": -1, "y1": 1, "x2": 3, "y2": -2 }
    ]
  }
}

// Response (Error)
{
  "success": false,
  "error": "无法识别图片内容"
}
```

---

## GeoGebra 命令参考

| 图形类型 | 命令格式 | 示例 |
|----------|----------|------|
| 点 | `名称=(x,y)` | `A=(2,3)` |
| 线段 | `名称=Segment((x1,y1),(x2,y2))` | `a=Segment((0,0),(5,5))` |
| 直线 | `名称=Line((x1,y1),(x2,y2))` | `l=Line((0,0),(1,1))` |
| 圆 | `名称=Circle((x,y),半径)` | `c=Circle((0,0),5)` |
| 多边形 | `名称=Polygon((x1,y1),(x2,y2),...)` | `p=Polygon((0,0),(5,0),(2.5,4))` |
| 文本 | `Text["文字",(x,y)]` | `Text["三角形ABC",(0,5)]` |

---

**文档结束**

> 本文档包含数学画板 MVP 完整实现计划，按阶段执行即可完成开发。
