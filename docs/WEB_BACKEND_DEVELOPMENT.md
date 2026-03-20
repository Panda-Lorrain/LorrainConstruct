# Web 后端 API 服务开发文档

> **目标**: 创建 Node.js + Express 后端服务，为 HarmonyOS 数学画板 App 提供 AI 分析和对话能力

**创建日期**: 2025-03-20
**技术栈**: Node.js + Express + TypeScript + Claude/OpenAI API
**预计工作量**: 9 小时

---

## 目录

1. [项目概述](#一项目概述)
2. [项目目录结构](#二项目目录结构)
3. [API 接口规范](#三api-接口规范)
4. [类型定义](#四类型定义)
5. [核心服务实现](#五核心服务实现)
6. [路由和控制器](#六路由和控制器)
7. [中间件](#七中间件)
8. [配置管理](#八配置管理)
9. [AI 提示词设计](#九ai-提示词设计)
10. [与 App 端对接](#十与-app-端对接)
11. [部署方案](#十一部署方案)
12. [测试验证](#十二测试验证)
13. [依赖清单](#十三依赖清单)

---

## 一、项目概述

### 1.1 背景

HarmonyOS 数学画板应用需要后端服务来：
1. 接收 App 端上传的数学题目图片
2. 调用 AI（Claude/OpenAI）进行图像识别和分析
3. 返回结构化的 MathModel 数据供 App 端渲染

### 1.2 技术选型

| 层级 | 技术 | 说明 |
|------|------|------|
| 运行时 | Node.js 20+ | LTS 版本 |
| 框架 | Express | 轻量级 Web 框架 |
| 语言 | TypeScript | 类型安全 |
| AI 服务 | Claude API / OpenAI API | 图像识别和对话 |
| 验证 | Joi | 请求参数验证 |
| 部署 | Docker | 容器化部署 |

### 1.3 数据流向

```
┌─────────────┐   Base64图片   ┌─────────────┐   图片+提示词   ┌─────────────┐
│  HarmonyOS  │ ────────────→ │   Express   │ ─────────────→ │  Claude API │
│     App     │               │   Backend   │                │  / OpenAI   │
└─────────────┘               └─────────────┘                └─────────────┘
       ↑                             │                              │
       │        MathModel            │         AI 响应文本          │
       └─────────────────────────────┴──────────────────────────────┘
```

---

## 二、项目目录结构

```
lorrain-backend/
├── src/
│   ├── index.ts                    # 应用入口
│   ├── app.ts                      # Express 应用配置
│   │
│   ├── config/
│   │   ├── index.ts                # 配置统一导出
│   │   ├── app.config.ts           # 应用配置（端口、CORS等）
│   │   └── ai.config.ts            # AI 服务配置
│   │
│   ├── routes/
│   │   ├── index.ts                # 路由统一导出
│   │   ├── analyze.route.ts        # 图片分析路由
│   │   └── chat.route.ts           # 对话路由
│   │
│   ├── controllers/
│   │   ├── analyze.controller.ts   # 图片分析控制器
│   │   └── chat.controller.ts      # 对话控制器
│   │
│   ├── services/
│   │   ├── ai/
│   │   │   ├── index.ts            # AI 服务统一导出
│   │   │   ├── ai-provider.interface.ts  # AI 提供者接口
│   │   │   ├── claude.service.ts   # Claude API 实现
│   │   │   ├── openai.service.ts   # OpenAI API 实现
│   │   │   └── ai.factory.ts       # AI 服务工厂
│   │   │
│   │   └── math/
│   │       ├── index.ts            # 数学服务统一导出
│   │       ├── math-parser.service.ts    # 数学解析服务
│   │       └── geometry-builder.service.ts # 几何构建服务
│   │
│   ├── models/
│   │   ├── index.ts                # 模型统一导出
│   │   ├── math-model.ts           # MathModel 类型定义
│   │   ├── geometry-shape.ts       # GeometryShape 类型定义
│   │   └── api-response.ts         # API 响应类型定义
│   │
│   ├── middlewares/
│   │   ├── index.ts                # 中间件统一导出
│   │   ├── error.middleware.ts     # 错误处理中间件
│   │   ├── validate.middleware.ts  # 请求验证中间件
│   │   └── rate-limit.middleware.ts # 限流中间件
│   │
│   ├── utils/
│   │   ├── index.ts                # 工具函数统一导出
│   │   ├── logger.ts               # 日志工具
│   │   └── validators.ts           # 验证工具
│   │
│   └── prompts/
│       ├── index.ts                # 提示词统一导出
│       ├── analyze-image.prompt.ts # 图片分析提示词
│       └── chat.prompt.ts          # 对话提示词
│
├── tests/
│   ├── unit/
│   │   ├── services/
│   │   └── utils/
│   └── integration/
│       ├── analyze.test.ts
│       └── chat.test.ts
│
├── .env.example                    # 环境变量示例
├── .env                            # 环境变量（不提交）
├── .gitignore
├── package.json
├── tsconfig.json
├── nodemon.json
├── Dockerfile
├── docker-compose.yml
└── README.md
```

---

## 三、API 接口规范

### 3.1 图片分析接口

**端点**: `POST /api/analyze-image`

**描述**: 分析数学题目图片，返回文字描述和 MathModel

**请求头**:
```
Content-Type: application/json
Authorization: Bearer {api_key} (可选)
```

**请求体**:
```json
{
  "image": "data:image/jpeg;base64,/9j/4AAQSkZJRg...",
  "mode": "fast"
}
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| image | string | 是 | Base64 编码的图片（含 data URI 前缀） |
| mode | string | 否 | 分析模式：`fast`（默认）或 `detailed` |

**成功响应** (200):
```json
{
  "success": true,
  "text": "这是一道关于三角形的题目。已知点A(2,3)、点B(-1,1)、点C(3,-2)，求三角形ABC的面积。",
  "model": {
    "version": "1.0",
    "shapes": [
      {
        "name": "A",
        "type": "point",
        "x": 2,
        "y": 3,
        "visible": true,
        "color": "#FF0000"
      },
      {
        "name": "B",
        "type": "point",
        "x": -1,
        "y": 1,
        "visible": true,
        "color": "#00FF00"
      },
      {
        "name": "C",
        "type": "point",
        "x": 3,
        "y": -2,
        "visible": true,
        "color": "#0000FF"
      },
      {
        "name": "a",
        "type": "segment",
        "x1": -1,
        "y1": 1,
        "x2": 3,
        "y2": -2,
        "visible": true,
        "color": "#000000"
      }
    ],
    "metadata": {
      "title": "三角形题目",
      "description": "已知三点求三角形面积",
      "createdAt": "2025-03-20T10:30:00.000Z"
    }
  }
}
```

**错误响应**:
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "图片数据不能为空"
  }
}
```

### 3.2 对话接口

**端点**: `POST /api/chat`

**描述**: 与 AI 进行数学对话

**请求体**:
```json
{
  "message": "帮我画一个等边三角形",
  "history": [
    {
      "role": "user",
      "content": "你好"
    },
    {
      "role": "assistant",
      "content": "你好！有什么可以帮助你的？"
    }
  ],
  "geometryState": "base64..."
}
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| message | string | 是 | 用户消息（最大 4000 字符） |
| history | array | 否 | 历史消息（最多 50 条） |
| geometryState | string | 否 | 当前画板状态（Base64） |

**成功响应** (200):
```json
{
  "reply": "好的，我来帮你画一个边长为5的等边三角形。",
  "geometryCommands": [
    "A = (0, 0)",
    "B = (5, 0)",
    "C = (2.5, 4.33)",
    "poly = Polygon(A, B, C)"
  ]
}
```

### 3.3 健康检查接口

**端点**: `GET /health`

**响应**:
```json
{
  "status": "ok",
  "timestamp": "2025-03-20T10:30:00.000Z"
}
```

### 3.4 错误码定义

| HTTP 状态码 | 错误码 | 说明 |
|------------|--------|------|
| 400 | VALIDATION_ERROR | 请求参数验证失败 |
| 401 | UNAUTHORIZED | 认证失败 |
| 429 | RATE_LIMIT_EXCEEDED | 请求过于频繁 |
| 500 | INTERNAL_ERROR | 服务器内部错误 |
| 502 | AI_SERVICE_ERROR | AI 服务异常 |

---

## 四、类型定义

### 4.1 MathModel 类型 (`src/models/math-model.ts`)

> **重要**: 必须与 App 端 `entry/src/main/ets/types/MathModel.ets` 保持一致

```typescript
/**
 * 图形类型
 */
export type ShapeType = 'point' | 'line' | 'segment' | 'circle' | 'polygon' | 'arc' | 'angle' | 'conic' | 'text'

/**
 * 坐标点
 */
export interface Coords {
  x: number
  y: number
}

/**
 * 几何图形
 */
export interface GeometryShape {
  /** 图形名称 */
  name: string
  /** 图形类型 */
  type: ShapeType
  /** 是否可见 */
  visible?: boolean
  /** 是否选中 */
  selected?: boolean
  /** 颜色（十六进制） */
  color?: string
  /** GeoGebra 原始数据 */
  ggbData?: Record<string, string | number>

  // ===== 点属性 =====
  x?: number
  y?: number
  label?: string

  // ===== 线/线段属性 =====
  x1?: number
  y1?: number
  x2?: number
  y2?: number
  startPoint?: string
  endPoint?: string

  // ===== 圆属性 =====
  radius?: number
  center?: string

  // ===== 多边形属性 =====
  points?: Coords[]
  vertices?: string[]

  // ===== 文本/曲线属性 =====
  equation?: string
  text?: string
  fontSize?: number
}

/**
 * 模型元数据
 */
export interface ModelMetadata {
  title?: string
  description?: string
  createdAt?: string
  updatedAt?: string
}

/**
 * 数学模型
 */
export interface MathModel {
  version: string
  shapes: GeometryShape[]
  metadata?: ModelMetadata
}
```

### 4.2 API 响应类型 (`src/models/api-response.ts`)

```typescript
import { MathModel } from './math-model'

/**
 * 图片分析请求
 */
export interface AnalyzeImageRequest {
  image: string
  mode?: 'fast' | 'detailed'
}

/**
 * 图片分析响应
 */
export interface AnalyzeImageResponse {
  success: boolean
  text: string
  model: MathModel
  error?: string
}

/**
 * 历史消息
 */
export interface HistoryMessage {
  role: 'user' | 'assistant'
  content: string
}

/**
 * 对话请求
 */
export interface ChatRequest {
  message: string
  history?: HistoryMessage[]
  geometryState?: string
}

/**
 * 对话响应
 */
export interface ChatResponse {
  reply: string
  content?: string  // 兼容字段
  geometryCommands?: string[]
}

/**
 * 通用 API 响应
 */
export interface ApiResponse<T = unknown> {
  success: boolean
  data?: T
  error?: {
    code: string
    message: string
    details?: Record<string, unknown>
  }
}
```

---

## 五、核心服务实现

### 5.1 AI 提供者接口 (`src/services/ai/ai-provider.interface.ts`)

```typescript
export interface AIConfig {
  apiKey: string
  baseUrl?: string
  model?: string
  timeout?: number
}

export interface AnalyzeResult {
  text: string
  rawResponse: unknown
}

export interface ChatResult {
  content: string
  requiresGeometry?: boolean
  geometryDescription?: string
}

export interface IAIProvider {
  analyzeImage(imageBase64: string, mode: 'fast' | 'detailed'): Promise<AnalyzeResult>
  chat(message: string, context?: string): Promise<ChatResult>
  getName(): string
}
```

### 5.2 Claude 服务实现 (`src/services/ai/claude.service.ts`)

```typescript
import Anthropic from '@anthropic-ai/sdk'
import { IAIProvider, AIConfig, AnalyzeResult, ChatResult } from './ai-provider.interface'
import { analyzeImagePrompt } from '../../prompts/analyze-image.prompt'
import { chatPrompt } from '../../prompts/chat.prompt'

export class ClaudeService implements IAIProvider {
  private client: Anthropic
  private model: string

  constructor(config: AIConfig) {
    this.client = new Anthropic({
      apiKey: config.apiKey,
      baseURL: config.baseUrl
    })
    this.model = config.model || 'claude-3-5-sonnet-20241022'
  }

  getName(): string {
    return 'claude'
  }

  async analyzeImage(imageBase64: string, mode: 'fast' | 'detailed'): Promise<AnalyzeResult> {
    const { mimeType, data } = this.parseBase64(imageBase64)

    const response = await this.client.messages.create({
      model: this.model,
      max_tokens: 4096,
      system: analyzeImagePrompt.system,
      messages: [
        {
          role: 'user',
          content: [
            {
              type: 'image',
              source: {
                type: 'base64',
                media_type: mimeType as 'image/jpeg' | 'image/png' | 'image/gif' | 'image/webp',
                data: data
              }
            },
            {
              type: 'text',
              text: analyzeImagePrompt.user(mode)
            }
          ]
        }
      ]
    })

    const text = response.content
      .filter(block => block.type === 'text')
      .map(block => (block as Anthropic.TextBlock).text)
      .join('\n')

    return { text, rawResponse: response }
  }

  async chat(message: string, context?: string): Promise<ChatResult> {
    const userPrompt = context
      ? `${context}\n\n用户问题：${message}`
      : message

    const response = await this.client.messages.create({
      model: this.model,
      max_tokens: 4096,
      system: chatPrompt.system,
      messages: [{ role: 'user', content: userPrompt }]
    })

    const content = response.content
      .filter(block => block.type === 'text')
      .map(block => (block as Anthropic.TextBlock).text)
      .join('\n')

    const requiresGeometry = content.includes('[GEOMETRY]')
    const geometryDescription = requiresGeometry
      ? this.extractGeometryDescription(content)
      : undefined

    return {
      content: content.replace(/\[GEOMETRY\].*?\[\/GEOMETRY\]/gs, '').trim(),
      requiresGeometry,
      geometryDescription
    }
  }

  private parseBase64(base64: string): { mimeType: string; data: string } {
    if (base64.startsWith('data:')) {
      const matches = base64.match(/^data:([^;]+);base64,(.+)$/)
      if (matches) {
        return { mimeType: matches[1], data: matches[2] }
      }
    }
    return { mimeType: 'image/png', data: base64 }
  }

  private extractGeometryDescription(content: string): string | undefined {
    const matches = content.match(/\[GEOMETRY\]([\s\S]*?)\[\/GEOMETRY\]/)
    return matches ? matches[1].trim() : undefined
  }
}
```

### 5.3 OpenAI 服务实现 (`src/services/ai/openai.service.ts`)

```typescript
import OpenAI from 'openai'
import { IAIProvider, AIConfig, AnalyzeResult, ChatResult } from './ai-provider.interface'
import { analyzeImagePrompt } from '../../prompts/analyze-image.prompt'
import { chatPrompt } from '../../prompts/chat.prompt'

export class OpenAIService implements IAIProvider {
  private client: OpenAI
  private model: string

  constructor(config: AIConfig) {
    this.client = new OpenAI({
      apiKey: config.apiKey,
      baseURL: config.baseUrl
    })
    this.model = config.model || 'gpt-4o'
  }

  getName(): string {
    return 'openai'
  }

  async analyzeImage(imageBase64: string, mode: 'fast' | 'detailed'): Promise<AnalyzeResult> {
    const response = await this.client.chat.completions.create({
      model: this.model,
      messages: [
        { role: 'system', content: analyzeImagePrompt.system },
        {
          role: 'user',
          content: [
            {
              type: 'image_url',
              image_url: {
                url: imageBase64.startsWith('data:')
                  ? imageBase64
                  : `data:image/png;base64,${imageBase64}`,
                detail: mode === 'detailed' ? 'high' : 'low'
              }
            },
            { type: 'text', text: analyzeImagePrompt.user(mode) }
          ]
        }
      ],
      max_tokens: 4096
    })

    return {
      text: response.choices[0]?.message?.content || '',
      rawResponse: response
    }
  }

  async chat(message: string, context?: string): Promise<ChatResult> {
    const userPrompt = context
      ? `${context}\n\n用户问题：${message}`
      : message

    const response = await this.client.chat.completions.create({
      model: this.model,
      messages: [
        { role: 'system', content: chatPrompt.system },
        { role: 'user', content: userPrompt }
      ],
      max_tokens: 4096
    })

    const content = response.choices[0]?.message?.content || ''

    return {
      content,
      requiresGeometry: content.includes('[GEOMETRY]'),
      geometryDescription: this.extractGeometryDescription(content)
    }
  }

  private extractGeometryDescription(content: string): string | undefined {
    const matches = content.match(/\[GEOMETRY\]([\s\S]*?)\[\/GEOMETRY\]/)
    return matches ? matches[1].trim() : undefined
  }
}
```

### 5.4 AI 服务工厂 (`src/services/ai/ai.factory.ts`)

```typescript
import { IAIProvider, AIConfig } from './ai-provider.interface'
import { ClaudeService } from './claude.service'
import { OpenAIService } from './openai.service'
import { config } from '../../config'

export type AIProviderType = 'claude' | 'openai'

export class AIProviderFactory {
  private static instances: Map<string, IAIProvider> = new Map()

  static create(provider?: AIProviderType): IAIProvider {
    const providerType = provider || config.ai.provider
    const cacheKey = providerType

    if (this.instances.has(cacheKey)) {
      return this.instances.get(cacheKey)!
    }

    let instance: IAIProvider
    const aiConfig: AIConfig = {
      apiKey: config.ai.apiKey,
      baseUrl: config.ai.baseUrl,
      model: config.ai.model,
      timeout: config.ai.timeout
    }

    switch (providerType) {
      case 'claude':
        instance = new ClaudeService(aiConfig)
        break
      case 'openai':
        instance = new OpenAIService(aiConfig)
        break
      default:
        throw new Error(`Unknown AI provider: ${providerType}`)
    }

    this.instances.set(cacheKey, instance)
    return instance
  }
}
```

### 5.5 数学解析服务 (`src/services/math/math-parser.service.ts`)

```typescript
import { MathModel, GeometryShape, ModelMetadata } from '../../models/math-model'

export class MathParserService {
  /**
   * 将 AI 返回的文本解析为 MathModel
   */
  async parseToMathModel(text: string): Promise<MathModel> {
    const shapes: GeometryShape[] = []

    // 1. 尝试解析 JSON 格式的模型数据
    const jsonMatch = text.match(/```json\n([\s\S]*?)\n```/)
    if (jsonMatch) {
      try {
        const jsonData = JSON.parse(jsonMatch[1])
        if (jsonData.shapes && Array.isArray(jsonData.shapes)) {
          return this.validateAndBuildModel(jsonData)
        }
      } catch (e) {
        // JSON 解析失败，继续使用文本解析
      }
    }

    // 2. 使用正则表达式解析几何图形
    shapes.push(...this.parsePoints(text))
    shapes.push(...this.parseLines(text))
    shapes.push(...this.parseSegments(text))
    shapes.push(...this.parseCircles(text))
    shapes.push(...this.parsePolygons(text))

    // 3. 构建元数据
    const metadata: ModelMetadata = {
      title: this.extractTitle(text),
      description: text.substring(0, 200),
      createdAt: new Date().toISOString()
    }

    return {
      version: '1.0',
      shapes,
      metadata
    }
  }

  /**
   * 解析点
   * 匹配格式: "A(2,3)" 或 "点A(2, 3)" 或 "A = (2, 3)"
   */
  private parsePoints(text: string): GeometryShape[] {
    const points: GeometryShape[] = []
    const regex = /(?:点\s*)?([A-Z])\s*[=\(]\s*\(\s*(-?\d+\.?\d*)\s*,\s*(-?\d+\.?\d*)\s*\)/g
    let match

    while ((match = regex.exec(text)) !== null) {
      points.push({
        name: match[1],
        type: 'point',
        x: parseFloat(match[2]),
        y: parseFloat(match[3]),
        visible: true,
        color: this.getColorForIndex(points.length)
      })
    }

    return points
  }

  /**
   * 解析直线
   * 匹配格式: "直线l: A, B" 或 "l = Line(A, B)"
   */
  private parseLines(text: string): GeometryShape[] {
    const lines: GeometryShape[] = []
    const regex = /(?:直线\s*)?([a-z])\s*[=:]\s*(?:Line)?\s*\(\s*([A-Z])\s*,\s*([A-Z])\s*\)/gi
    let match

    while ((match = regex.exec(text)) !== null) {
      lines.push({
        name: match[1],
        type: 'line',
        startPoint: match[2],
        endPoint: match[3],
        visible: true,
        color: '#000000'
      })
    }

    return lines
  }

  /**
   * 解析线段
   * 匹配格式: "线段AB" 或 "AB = Segment(A, B)"
   */
  private parseSegments(text: string): GeometryShape[] {
    const segments: GeometryShape[] = []
    const regex = /(?:线段\s*)?([A-Z]{2})\s*(?:= Segment\(\s*([A-Z])\s*,\s*([A-Z])\s*\))?/g
    let match

    while ((match = regex.exec(text)) !== null) {
      const name = match[1]
      segments.push({
        name: name.toLowerCase(),
        type: 'segment',
        startPoint: name[0],
        endPoint: name[1],
        visible: true,
        color: '#000000'
      })
    }

    return segments
  }

  /**
   * 解析圆
   * 匹配格式: "圆O，半径3" 或 "c = Circle(O, 3)"
   */
  private parseCircles(text: string): GeometryShape[] {
    const circles: GeometryShape[] = []
    const radiusRegex = /(?:圆\s*)?([A-Za-z])\s*[=,，]\s*(?:半径\s*)?(\d+\.?\d*)/g
    const circleRegex = /([a-z])\s*=\s*Circle\(\s*([A-Z])\s*,\s*(\d+\.?\d*)\s*\)/gi
    let match

    while ((match = radiusRegex.exec(text)) !== null) {
      circles.push({
        name: match[1].toLowerCase(),
        type: 'circle',
        center: match[1].toUpperCase(),
        radius: parseFloat(match[2]),
        visible: true,
        color: '#000000'
      })
    }

    while ((match = circleRegex.exec(text)) !== null) {
      circles.push({
        name: match[1].toLowerCase(),
        type: 'circle',
        center: match[2],
        radius: parseFloat(match[3]),
        visible: true,
        color: '#000000'
      })
    }

    return circles
  }

  /**
   * 解析多边形
   * 匹配格式: "三角形ABC" 或 "t = Polygon(A, B, C)"
   */
  private parsePolygons(text: string): GeometryShape[] {
    const polygons: GeometryShape[] = []
    const triangleRegex = /(?:三角形\s*)?([A-Z]{3})/g
    const polygonRegex = /([a-z])\s*=\s*Polygon\(\s*([A-Z,\s]+)\s*\)/gi
    let match

    while ((match = triangleRegex.exec(text)) !== null) {
      const vertices = match[1].split('')
      polygons.push({
        name: `poly_${vertices.join('')}`,
        type: 'polygon',
        vertices,
        visible: true,
        color: 'rgba(100, 150, 255, 0.3)'
      })
    }

    while ((match = polygonRegex.exec(text)) !== null) {
      const vertices = match[2].split(',').map(v => v.trim())
      polygons.push({
        name: match[1],
        type: 'polygon',
        vertices,
        visible: true,
        color: 'rgba(100, 150, 255, 0.3)'
      })
    }

    return polygons
  }

  private extractTitle(text: string): string {
    const lines = text.split('\n')
    for (const line of lines) {
      const trimmed = line.trim()
      if (trimmed && !trimmed.startsWith('```')) {
        return trimmed.substring(0, 50)
      }
    }
    return '未命名模型'
  }

  private validateAndBuildModel(data: any): MathModel {
    return {
      version: data.version || '1.0',
      shapes: data.shapes.map((shape: any) => ({
        ...shape,
        visible: shape.visible ?? true,
        color: shape.color || this.getColorForType(shape.type)
      })),
      metadata: {
        title: data.metadata?.title || 'AI 生成的模型',
        description: data.metadata?.description || '',
        createdAt: new Date().toISOString()
      }
    }
  }

  private getColorForIndex(index: number): string {
    const colors = ['#FF0000', '#00FF00', '#0000FF', '#FFA500', '#800080', '#008080']
    return colors[index % colors.length]
  }

  private getColorForType(type: string): string {
    const colorMap: Record<string, string> = {
      point: '#FF0000',
      line: '#000000',
      segment: '#000000',
      circle: '#0000FF',
      polygon: 'rgba(100, 150, 255, 0.3)'
    }
    return colorMap[type] || '#000000'
  }
}
```

### 5.6 几何构建服务 (`src/services/math/geometry-builder.service.ts`)

```typescript
export class GeometryBuilderService {
  /**
   * 将几何描述转换为 GeoGebra 命令
   */
  buildCommands(description: string): string[] {
    const commands: string[] = []
    const lines = description.split('\n')

    for (const line of lines) {
      const trimmed = line.trim()
      if (!trimmed || trimmed.startsWith('#')) continue

      // 解析命令格式: "命令名(参数1, 参数2, ...)"
      const cmdMatch = trimmed.match(/^(\w+)\(([^)]*)\)$/)
      if (cmdMatch) {
        commands.push(trimmed)
        continue
      }

      // 解析简化格式
      const simplifiedCmd = this.parseSimplifiedCommand(trimmed)
      if (simplifiedCmd) {
        commands.push(simplifiedCmd)
      }
    }

    return commands
  }

  private parseSimplifiedCommand(line: string): string | null {
    // 点: A(2, 3) -> A = (2, 3)
    const pointMatch = line.match(/^([A-Z])\(([^)]+)\)$/)
    if (pointMatch) {
      return `${pointMatch[1]} = (${pointMatch[2]})`
    }

    // 线段/多边形
    if (line.includes('Segment') || line.includes('Polygon')) {
      return line
    }

    return null
  }
}
```

---

## 六、路由和控制器

### 6.1 路由入口 (`src/routes/index.ts`)

```typescript
import { Router } from 'express'
import analyzeRouter from './analyze.route'
import chatRouter from './chat.route'

const router = Router()

router.use('/api/analyze-image', analyzeRouter)
router.use('/api/chat', chatRouter)

// 健康检查
router.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() })
})

export default router
```

### 6.2 图片分析路由 (`src/routes/analyze.route.ts`)

```typescript
import { Router } from 'express'
import { AnalyzeController } from '../controllers/analyze.controller'
import { validateRequest } from '../middlewares/validate.middleware'
import { analyzeImageSchema } from '../utils/validators'

const router = Router()
const analyzeController = new AnalyzeController()

router.post(
  '/',
  validateRequest(analyzeImageSchema),
  analyzeController.analyze.bind(analyzeController)
)

export default router
```

### 6.3 对话路由 (`src/routes/chat.route.ts`)

```typescript
import { Router } from 'express'
import { ChatController } from '../controllers/chat.controller'
import { validateRequest } from '../middlewares/validate.middleware'
import { chatSchema } from '../utils/validators'

const router = Router()
const chatController = new ChatController()

router.post(
  '/',
  validateRequest(chatSchema),
  chatController.chat.bind(chatController)
)

export default router
```

### 6.4 图片分析控制器 (`src/controllers/analyze.controller.ts`)

```typescript
import { Request, Response, NextFunction } from 'express'
import { AIProviderFactory } from '../services/ai/ai.factory'
import { MathParserService } from '../services/math/math-parser.service'
import { logger } from '../utils/logger'
import { AnalyzeImageResponse } from '../models/api-response'

export class AnalyzeController {
  private aiService = AIProviderFactory.create()
  private mathParser = new MathParserService()

  async analyze(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { image, mode = 'fast' } = req.body

      logger.info('Starting image analysis', { mode })

      // 1. 调用 AI 进行图片分析
      const aiResult = await this.aiService.analyzeImage(image, mode)

      // 2. 解析 AI 返回的文本，提取几何信息
      const mathModel = await this.mathParser.parseToMathModel(aiResult.text)

      // 3. 构建响应
      const response: AnalyzeImageResponse = {
        success: true,
        text: aiResult.text,
        model: mathModel
      }

      logger.info('Image analysis completed', {
        shapesCount: mathModel.shapes.length
      })

      res.json(response)
    } catch (error) {
      logger.error('Image analysis failed', { error })
      next(error)
    }
  }
}
```

### 6.5 对话控制器 (`src/controllers/chat.controller.ts`)

```typescript
import { Request, Response, NextFunction } from 'express'
import { AIProviderFactory } from '../services/ai/ai.factory'
import { GeometryBuilderService } from '../services/math/geometry-builder.service'
import { logger } from '../utils/logger'
import { ChatResponse } from '../models/api-response'

export class ChatController {
  private aiService = AIProviderFactory.create()
  private geometryBuilder = new GeometryBuilderService()

  async chat(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { message, history = [], geometryState } = req.body

      logger.info('Processing chat message', {
        messageLength: message.length,
        historyLength: history.length,
        hasGeometryState: !!geometryState
      })

      // 1. 构建上下文
      const context = this.buildContext(history, geometryState)

      // 2. 调用 AI 进行对话
      const aiResponse = await this.aiService.chat(message, context)

      // 3. 检查是否需要生成几何命令
      let geometryCommands: string[] | undefined
      if (aiResponse.requiresGeometry && aiResponse.geometryDescription) {
        geometryCommands = this.geometryBuilder.buildCommands(aiResponse.geometryDescription)
      }

      // 4. 构建响应
      const response: ChatResponse = {
        reply: aiResponse.content,
        geometryCommands
      }

      logger.info('Chat completed', {
        replyLength: response.reply.length,
        hasCommands: !!geometryCommands
      })

      res.json(response)
    } catch (error) {
      logger.error('Chat failed', { error })
      next(error)
    }
  }

  private buildContext(
    history: Array<{ role: string; content: string }>,
    geometryState?: string
  ): string {
    let context = ''

    if (history.length > 0) {
      context += '历史对话：\n'
      history.forEach(msg => {
        context += `${msg.role === 'user' ? '用户' : '助手'}: ${msg.content}\n`
      })
    }

    if (geometryState) {
      context += '\n当前画板状态：\n' + geometryState
    }

    return context
  }
}
```

---

## 七、中间件

### 7.1 错误处理中间件 (`src/middlewares/error.middleware.ts`)

```typescript
import { Request, Response, NextFunction } from 'express'
import { logger } from '../utils/logger'

export interface AppError extends Error {
  statusCode?: number
  code?: string
  details?: Record<string, unknown>
}

export class ErrorHandler {
  static handle(err: AppError, req: Request, res: Response, next: NextFunction): void {
    const statusCode = err.statusCode || 500
    const errorCode = err.code || 'INTERNAL_ERROR'

    logger.error('Request error', {
      statusCode,
      errorCode,
      message: err.message,
      stack: err.stack,
      path: req.path,
      method: req.method
    })

    res.status(statusCode).json({
      success: false,
      error: {
        code: errorCode,
        message: err.message,
        details: process.env.NODE_ENV === 'development' ? err.details : undefined
      }
    })
  }
}

// 自定义错误类
export class ValidationError extends Error implements AppError {
  statusCode = 400
  code = 'VALIDATION_ERROR'
  details?: Record<string, unknown>

  constructor(message: string, details?: Record<string, unknown>) {
    super(message)
    this.details = details
  }
}

export class AIError extends Error implements AppError {
  statusCode = 502
  code = 'AI_SERVICE_ERROR'
  details?: Record<string, unknown>

  constructor(message: string, details?: Record<string, unknown>) {
    super(message)
    this.details = details
  }
}

export class RateLimitError extends Error implements AppError {
  statusCode = 429
  code = 'RATE_LIMIT_EXCEEDED'

  constructor(message: string = '请求过于频繁，请稍后再试') {
    super(message)
  }
}
```

### 7.2 请求验证中间件 (`src/middlewares/validate.middleware.ts`)

```typescript
import { Request, Response, NextFunction } from 'express'
import { ValidationError } from './error.middleware'
import Joi from 'joi'

export function validateRequest(schema: Joi.Schema) {
  return (req: Request, res: Response, next: NextFunction): void => {
    const { error, value } = schema.validate(req.body, {
      abortEarly: false,
      stripUnknown: true
    })

    if (error) {
      const details = error.details.reduce((acc, detail) => {
        acc[detail.path.join('.')] = detail.message
        return acc
      }, {} as Record<string, string>)

      next(new ValidationError('请求参数验证失败', details))
      return
    }

    req.body = value
    next()
  }
}
```

### 7.3 验证器定义 (`src/utils/validators.ts`)

```typescript
import Joi from 'joi'

export const analyzeImageSchema = Joi.object({
  image: Joi.string()
    .required()
    .custom((value, helpers) => {
      if (!value.startsWith('data:image/') && !/^[A-Za-z0-9+/=]+$/.test(value)) {
        return helpers.error('any.invalid')
      }
      return value
    })
    .messages({
      'any.required': '图片数据不能为空',
      'any.invalid': '图片格式无效，需要 Base64 编码'
    }),

  mode: Joi.string()
    .valid('fast', 'detailed')
    .default('fast')
    .messages({
      'any.only': '模式必须是 fast 或 detailed'
    })
})

export const chatSchema = Joi.object({
  message: Joi.string()
    .required()
    .max(4000)
    .messages({
      'any.required': '消息内容不能为空',
      'string.max': '消息长度不能超过 4000 字符'
    }),

  history: Joi.array()
    .items(
      Joi.object({
        role: Joi.string().valid('user', 'assistant').required(),
        content: Joi.string().required()
      })
    )
    .max(50)
    .optional()
    .messages({
      'array.max': '历史消息不能超过 50 条'
    }),

  geometryState: Joi.string()
    .max(100000)
    .optional()
})
```

---

## 八、配置管理

### 8.1 应用配置 (`src/config/app.config.ts`)

```typescript
export const appConfig = {
  port: parseInt(process.env.PORT || '3000', 10),
  env: process.env.NODE_ENV || 'development',

  cors: {
    origin: process.env.CORS_ORIGIN || '*',
    credentials: true
  },

  rateLimit: {
    windowMs: parseInt(process.env.RATE_LIMIT_WINDOW || '60000', 10),
    max: parseInt(process.env.RATE_LIMIT_MAX || '100', 10)
  },

  bodyLimit: {
    json: '10mb',
    urlencoded: '10mb'
  }
}
```

### 8.2 AI 配置 (`src/config/ai.config.ts`)

```typescript
export const aiConfig = {
  provider: (process.env.AI_PROVIDER || 'claude') as 'claude' | 'openai',
  apiKey: process.env.AI_API_KEY || '',
  baseUrl: process.env.AI_BASE_URL || undefined,
  model: process.env.AI_MODEL || undefined,
  timeout: parseInt(process.env.AI_TIMEOUT || '60000', 10),

  claude: {
    model: process.env.CLAUDE_MODEL || 'claude-3-5-sonnet-20241022',
    maxTokens: parseInt(process.env.CLAUDE_MAX_TOKENS || '4096', 10)
  },

  openai: {
    model: process.env.OPENAI_MODEL || 'gpt-4o',
    maxTokens: parseInt(process.env.OPENAI_MAX_TOKENS || '4096', 10)
  }
}
```

### 8.3 配置统一导出 (`src/config/index.ts`)

```typescript
import { appConfig } from './app.config'
import { aiConfig } from './ai.config'

export const config = {
  app: appConfig,
  ai: aiConfig
}

export function validateConfig(): void {
  if (!aiConfig.apiKey) {
    throw new Error('AI_API_KEY environment variable is required')
  }
}
```

### 8.4 Express 应用配置 (`src/app.ts`)

```typescript
import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import rateLimit from 'express-rate-limit'
import { config, validateConfig } from './config'
import router from './routes'
import { ErrorHandler } from './middlewares/error.middleware'
import { logger } from './utils/logger'

validateConfig()

const app = express()

app.use(helmet())
app.use(cors(config.app.cors))
app.use(express.json({ limit: config.app.bodyLimit.json }))
app.use(express.urlencoded({ extended: true, limit: config.app.bodyLimit.urlencoded }))

const limiter = rateLimit({
  windowMs: config.app.rateLimit.windowMs,
  max: config.app.rateLimit.max,
  message: {
    success: false,
    error: { code: 'RATE_LIMIT_EXCEEDED', message: '请求过于频繁，请稍后再试' }
  }
})
app.use('/api/', limiter)

app.use((req, res, next) => {
  logger.info(`${req.method} ${req.path}`, { ip: req.ip })
  next()
})

app.use(router)

app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: { code: 'NOT_FOUND', message: '请求的资源不存在' }
  })
})

app.use(ErrorHandler.handle)

export default app
```

### 8.5 应用入口 (`src/index.ts`)

```typescript
import dotenv from 'dotenv'
dotenv.config()

import app from './app'
import { config } from './config'
import { logger } from './utils/logger'

app.listen(config.app.port, () => {
  logger.info(`Server running on port ${config.app.port}`, {
    env: config.app.env,
    aiProvider: config.ai.provider
  })
})
```

### 8.6 环境变量 (`.env.example`)

```bash
# 应用配置
NODE_ENV=development
PORT=3000
CORS_ORIGIN=*

# 速率限制
RATE_LIMIT_WINDOW=60000
RATE_LIMIT_MAX=100

# AI 配置
AI_PROVIDER=claude
AI_API_KEY=your-api-key-here
# AI_BASE_URL=https://api.anthropic.com
AI_TIMEOUT=60000

# Claude 配置
CLAUDE_MODEL=claude-3-5-sonnet-20241022
CLAUDE_MAX_TOKENS=4096

# OpenAI 配置（可选）
# OPENAI_MODEL=gpt-4o
# OPENAI_MAX_TOKENS=4096

# 日志
LOG_LEVEL=info
```

---

## 九、AI 提示词设计

### 9.1 图片分析提示词 (`src/prompts/analyze-image.prompt.ts`)

```typescript
export const analyzeImagePrompt = {
  system: `你是一个专业的数学题目分析助手。你的任务是分析用户上传的数学题目图片，识别其中的几何图形，并输出结构化的数据。

你需要：
1. 识别图片中的所有文字内容
2. 识别图片中的所有几何图形（点、线、圆、多边形等）
3. 提取每个图形的坐标、参数
4. 输出 JSON 格式的数学模型

输出格式要求：
1. 首先用自然语言描述题目内容
2. 然后输出一个 JSON 代码块，包含完整的 MathModel 结构

MathModel 结构示例：
\`\`\`json
{
  "version": "1.0",
  "shapes": [
    {
      "name": "A",
      "type": "point",
      "x": 2,
      "y": 3,
      "visible": true,
      "color": "#FF0000"
    },
    {
      "name": "a",
      "type": "segment",
      "x1": -1,
      "y1": 1,
      "x2": 3,
      "y2": -2,
      "visible": true,
      "color": "#000000"
    }
  ],
  "metadata": {
    "title": "题目标题",
    "description": "题目描述"
  }
}
\`\`\`

支持的图形类型：
- point: 点，需要 x, y 坐标
- line: 直线，需要 x1, y1, x2, y2
- segment: 线段，需要 x1, y1, x2, y2
- circle: 圆，需要 x, y (圆心), radius
- polygon: 多边形，需要 points 数组 [{x, y}, ...]

请确保坐标值合理，图形之间关系正确。`,

  user: (mode: 'fast' | 'detailed') => {
    if (mode === 'fast') {
      return '请快速分析这张图片中的数学题目，识别几何图形并输出 MathModel。'
    }
    return '请详细分析这张图片中的数学题目，识别所有几何元素（包括辅助线、标注等），并输出完整的 MathModel。'
  }
}
```

### 9.2 对话提示词 (`src/prompts/chat.prompt.ts`)

```typescript
export const chatPrompt = {
  system: `你是一个专业的数学教学助手，擅长几何学和代数。你的任务是帮助用户理解和解决数学问题。

你的回答应该：
1. 清晰、准确、有教育意义
2. 提供步骤化的解题思路
3. 在需要时生成几何图形命令

如果你需要生成几何图形来辅助说明，请在回答末尾使用特殊标记：

[GEOMETRY]
// 这里是 GeoGebra 命令，每行一个
A = (0, 0)
B = (5, 0)
C = (2, 4)
t = Polygon(A, B, C)
[/GEOMETRY]

常用 GeoGebra 命令：
- 点: A = (2, 3)
- 线段: s = Segment(A, B)
- 直线: l = Line(A, B)
- 圆（圆心+半径）: c = Circle(A, 3)
- 圆（三点定圆）: c = Circle(A, B, C)
- 多边形: poly = Polygon(A, B, C)
- 交点: D = Intersect(l, c)
- 中点: M = Midpoint(A, B)
- 垂线: p = PerpendicularLine(A, l)
- 平行线: p = Parallel(A, l)
- 设置颜色: SetColor(A, 255, 0, 0)

请用中文回答问题。`
}
```

---

## 十、与 App 端对接

### 10.1 App 端需要修改的文件

**文件**: `entry/src/main/ets/services/AIService.ets`

```typescript
// 第 67-71 行，修改配置
private static config: AIConfig = {
  baseUrl: 'https://your-backend-domain.com',  // 替换为后端服务地址
  apiKey: 'your-app-api-key',                  // App 标识（可选）
  timeout: 60000                               // 增加超时时间
}

// 第 74 行，关闭 Mock 模式
private static mockMode: boolean = false
```

### 10.2 API 端点对照

| App 方法 | 后端端点 | 说明 |
|----------|----------|------|
| `AIService.analyzeImage()` | `POST /api/analyze-image` | 图片分析 |
| `AIService.chat()` | `POST /api/chat` | 对话 |
| `AIService.recognizeImage()` | `POST /recognize` | 图像识别（待实现） |

### 10.3 数据格式一致性检查

确保后端返回的 `MathModel` 与 App 端定义完全一致：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| version | string | 是 | 版本号，如 "1.0" |
| shapes | GeometryShape[] | 是 | 几何图形数组 |
| metadata.title | string | 否 | 模型标题 |
| metadata.description | string | 否 | 模型描述 |
| metadata.createdAt | string | 否 | 创建时间 (ISO 8601) |

### 10.4 错误处理

App 端应处理以下错误情况：

| HTTP 状态码 | 错误码 | App 端处理建议 |
|------------|--------|---------------|
| 400 | VALIDATION_ERROR | 检查请求格式，提示用户 |
| 401 | UNAUTHORIZED | 检查 API Key 配置 |
| 429 | RATE_LIMIT_EXCEEDED | 提示用户稍后再试 |
| 500 | INTERNAL_ERROR | 提示用户稍后再试 |
| 502 | AI_SERVICE_ERROR | 提示用户稍后再试 |

---

## 十一、部署方案

### 11.1 Dockerfile

```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY dist ./dist

EXPOSE 3000

CMD ["node", "dist/index.js"]
```

### 11.2 docker-compose.yml

```yaml
version: '3.8'
services:
  lorrain-backend:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - AI_PROVIDER=claude
      - AI_API_KEY=${AI_API_KEY}
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
```

### 11.3 部署命令

```bash
# 构建
docker build -t lorrain-backend .

# 运行
docker run -d \
  -p 3000:3000 \
  -e AI_API_KEY=your-key \
  --name lorrain-backend \
  lorrain-backend

# 或使用 docker-compose
docker-compose up -d
```

---

## 十二、测试验证

### 12.1 单元测试

测试 `math-parser.service.ts` 的解析逻辑：

```typescript
describe('MathParserService', () => {
  it('should parse points correctly', async () => {
    const parser = new MathParserService()
    const result = await parser.parseToMathModel('A(2,3), B(-1,1)')
    expect(result.shapes).toHaveLength(2)
    expect(result.shapes[0].type).toBe('point')
  })
})
```

### 12.2 集成测试

```bash
# 测试图片分析接口
curl -X POST http://localhost:3000/api/analyze-image \
  -H "Content-Type: application/json" \
  -d '{"image": "data:image/png;base64,...", "mode": "fast"}'

# 测试对话接口
curl -X POST http://localhost:3000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "画一个三角形"}'

# 健康检查
curl http://localhost:3000/health
```

### 12.3 端到端测试

1. 启动后端服务
2. 修改 App 端 AIService 配置
3. 在 App 中上传数学题目图片
4. 验证画板是否正确渲染

### 12.4 性能指标

| 指标 | 目标值 |
|------|--------|
| 图片分析响应时间 | < 10s |
| 对话响应时间 | < 5s |
| 并发请求 | 100/min |

---

## 十三、依赖清单

### package.json

```json
{
  "name": "lorrain-backend",
  "version": "1.0.0",
  "description": "Web backend for LorrainConstruct math drawing app",
  "main": "dist/index.js",
  "scripts": {
    "dev": "nodemon",
    "build": "tsc",
    "start": "node dist/index.js",
    "test": "jest"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "helmet": "^7.1.0",
    "express-rate-limit": "^7.1.5",
    "joi": "^17.11.0",
    "dotenv": "^16.3.1",
    "@anthropic-ai/sdk": "^0.27.0",
    "openai": "^4.24.0"
  },
  "devDependencies": {
    "typescript": "^5.3.3",
    "@types/node": "^20.10.0",
    "@types/express": "^4.17.21",
    "@types/cors": "^2.8.17",
    "ts-node": "^10.9.2",
    "nodemon": "^3.0.2",
    "jest": "^29.7.0",
    "@types/jest": "^29.5.11",
    "ts-jest": "^29.1.1"
  }
}
```

### tsconfig.json

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "commonjs",
    "lib": ["ES2020"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist", "tests"]
}
```

### nodemon.json

```json
{
  "watch": ["src"],
  "ext": "ts",
  "ignore": ["src/**/*.spec.ts"],
  "exec": "ts-node src/index.ts"
}
```

### .gitignore

```
node_modules/
dist/
.env
*.log
.DS_Store
```

---

## 附录：实现优先级

| 优先级 | 任务 | 预计时间 |
|--------|------|----------|
| P0 | 项目初始化 + 基础框架 | 30 分钟 |
| P0 | 类型定义（MathModel） | 30 分钟 |
| P0 | Claude/OpenAI 服务实现 | 2 小时 |
| P0 | 数学解析服务 | 2 小时 |
| P0 | 控制器和路由 | 1 小时 |
| P1 | 错误处理中间件 | 1 小时 |
| P1 | 请求验证 | 30 分钟 |
| P2 | 单元测试 | 1 小时 |
| P2 | Docker 部署配置 | 30 分钟 |
| **总计** | | **约 9 小时** |

---

## 十四、ArkWeb 集成补充说明

> **更新时间**: 2025-03-20
> **目的**: 补充与 HarmonyOS App 端 ArkWeb 集成的技术细节和验证要点

### 14.1 ArkWeb 能力概述

根据 [HarmonyOS ArkWeb 官方文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/web-component-overview-V5)：

| 能力 | 说明 | 相关 API |
|------|------|----------|
| **JavaScript 交互** | 原生与 H5 双向通信 | `javaScriptProxy`, `runJavaScript` |
| **生命周期管理** | 页面加载状态监听 | `onPageBegin`, `onPageEnd` |
| **安全与隐私** | Cookie、存储、权限管理 | - |
| **渲染控制** | 深色模式、字体、同层渲染 | - |

**约束条件**：
- Web 内核版本：基于 Chromium M114
- JavaScript 互调需要正确配置 `javaScriptProxy`

### 14.2 App 端 ArkWeb 实现架构

```
┌─────────────────────────────────────────────────────────────────┐
│                        HarmonyOS App                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────┐      ┌─────────────────┐                  │
│  │  GeoGebraWeb    │      │  BridgeService  │                  │
│  │  .ets           │◄────►│  .ets           │                  │
│  │                 │      │                 │                  │
│  │  Web 组件封装    │      │  桥接通信服务    │                  │
│  └────────┬────────┘      └────────┬────────┘                  │
│           │                        │                           │
│           │ javaScriptProxy        │                           │
│           ▼                        │                           │
│  ┌─────────────────┐               │                           │
│  │  rawfile/       │               │                           │
│  │  geogebra/      │               │                           │
│  │  index.html     │               │                           │
│  │                 │               │                           │
│  │  GeoGebra JS    │               │                           │
│  │  (WebView)      │               │                           │
│  └─────────────────┘               │                           │
│                                     │                           │
│  ┌─────────────────┐               │                           │
│  │  AIService.ets  │               │                           │
│  │                 │               │                           │
│  │  http.createHttp│               │                           │
│  └────────┬────────┘               │                           │
│           │                        │                           │
└───────────┼────────────────────────┼───────────────────────────┘
            │                        │
            │ HTTP POST              │
            ▼                        │
┌───────────────────────────────────┼───────────────────────────┐
│              Web 后端 API          │                           │
│                                   │                           │
│  POST /api/analyze-image          │                           │
│  POST /api/chat                   │                           │
│                                   │                           │
└───────────────────────────────────┴───────────────────────────┘
```

### 14.3 BridgeService 桥接机制

App 端通过 `javaScriptProxy` 注入桥接对象：

```typescript
// GeoGebraWeb.ets
.javaScriptProxy({
  controller: this.controller,
  object: BridgeService.createBridge(this.controller),
  name: 'nativeBridge',        // H5 中用 window.nativeBridge 访问
  methodList: [
    'onMessage',    // 接收消息
    'onExport',     // 导出请求
    'onError',      // 错误报告
    'onReady'       // GeoGebra 就绪
  ]
})
```

**对应的 H5 侧代码** (`rawfile/geogebra/index.html`)：

```javascript
// H5 调用原生方法
window.nativeBridge.onReady();

// 原生调用 H5 方法
webviewController.runJavaScript('evalCommand("A=(2,3)")');
```

### 14.4 完整数据流向验证

```
┌─────────────────────────────────────────────────────────────────┐
│  步骤 1: App 上传图片                                            │
├─────────────────────────────────────────────────────────────────┤
│  用户选择图片 → ImageService.selectImage()                      │
│              → imageToBase64()                                  │
│              → AIService.analyzeImage()                         │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│  步骤 2: 后端 AI 分析                                            │
├─────────────────────────────────────────────────────────────────┤
│  POST /api/analyze-image                                        │
│  {                                                              │
│    "image": "data:image/jpeg;base64,...",                       │
│    "mode": "fast"                                               │
│  }                                                              │
│                                                                 │
│  → Claude/OpenAI 识别图片                                       │
│  → MathParserService 解析几何信息                               │
│  → 返回 MathModel JSON                                          │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│  步骤 3: App 解析响应                                            │
├─────────────────────────────────────────────────────────────────┤
│  AIService.analyzeImage() 返回:                                 │
│  {                                                              │
│    text: "这是一道关于三角形的题目...",                         │
│    model: MathModel  // 包含 shapes 数组                        │
│  }                                                              │
│                                                                 │
│  → MathModelService.toGGBCommands(model)                        │
│  → 转换为 GeoGebra 命令数组:                                     │
│    [                                                            │
│      "A = (2, 3)",                                             │
│      "B = (-1, 1)",                                            │
│      "C = (3, -2)",                                            │
│      "a = Segment(A, B)"                                       │
│    ]                                                           │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│  步骤 4: WebView 执行命令                                        │
├─────────────────────────────────────────────────────────────────┤
│  GeoGebraWeb.initialCommands = commandsArray                    │
│                                                                 │
│  → 等待 isReady = true                                          │
│  → for (cmd of commands) {                                      │
│      await BridgeService.callJS('evalCommand', cmd)            │
│    }                                                            │
│                                                                 │
│  → GeoGebra 画板渲染图形                                        │
└─────────────────────────────────────────────────────────────────┘
```

### 14.5 MathModel 转换逻辑

**BridgeService.modelToGGBCommands()** 实现细节：

```typescript
static modelToGGBCommands(model: MathModel): string[] {
  const commands: string[] = []

  for (const shape of model.shapes) {
    let cmd = ''

    switch (shape.type) {
      case 'point':
        cmd = `${shape.name} = (${shape.x}, ${shape.y})`
        break
      case 'line':
        cmd = `${shape.name} = Line((${shape.x1}, ${shape.y1}), (${shape.x2}, ${shape.y2}))`
        break
      case 'segment':
        cmd = `${shape.name} = Segment((${shape.x1}, ${shape.y1}), (${shape.x2}, ${shape.y2}))`
        break
      case 'circle':
        cmd = `${shape.name} = Circle((${shape.x}, ${shape.y}), ${shape.radius})`
        break
      case 'polygon':
        const points = shape.points!.map(p => `(${p.x}, ${p.y})`).join(', ')
        cmd = `${shape.name} = Polygon(${points})`
        break
    }

    if (cmd) commands.push(cmd)
  }

  return commands
}
```

**风险点**：
- 坐标值为 `undefined` 或字符串会导致命令失败
- 建议在后端增加数据验证

---

## 十五、可行性验证与风险评估

### 15.1 分阶段验证计划

```
Phase 1: Mock 验证 (不依赖后端)
├── 使用 App 的 Mock 模式 (AIService.enableMockMode(true))
├── 验证 GeoGebra 命令执行是否正常
├── 确认画板渲染结果符合预期
└── 预计时间: 30 分钟

Phase 2: 接口联调
├── 后端实现 /api/analyze-image 接口
├── App 关闭 Mock 模式，配置真实 API 地址
├── 验证数据格式完全匹配
└── 预计时间: 1 小时

Phase 3: 边界测试
├── 大图片测试 (>5MB)
├── 无效/损坏的图片
├── 网络超时场景
├── AI 返回错误格式数据
└── 预计时间: 1 小时
```

### 15.2 潜在风险与缓解措施

| 风险 | 严重性 | 影响 | 缓解措施 |
|------|--------|------|----------|
| **CORS 配置问题** | HIGH | App 请求被拦截 | 后端配置 `origin: '*'` 或指定域名 |
| **AI 响应超时** | MEDIUM | 用户体验差 | 设置 >30s 超时，添加重试机制 |
| **坐标数据无效** | MEDIUM | 命令执行失败 | 后端添加 shapes 数据验证 |
| **WebView 时序问题** | LOW | 命令执行失败 | App 已有等待就绪机制 |
| **大图片内存溢出** | MEDIUM | App 崩溃 | 后端限制图片大小，App 端压缩 |
| **MathModel 格式不一致** | HIGH | 解析失败 | 前后端共享类型定义文件 |

### 15.3 后端需要补充的配置

#### CORS 配置
```typescript
// src/config/app.config.ts
export const appConfig = {
  cors: {
    origin: process.env.CORS_ORIGIN || '*',  // 生产环境建议指定域名
    credentials: true,
    methods: ['GET', 'POST'],
    allowedHeaders: ['Content-Type', 'Authorization']
  }
}
```

#### 请求数据验证
```typescript
// src/utils/validators.ts
export function validateMathModel(model: any): boolean {
  if (!model.version || typeof model.version !== 'string') {
    return false
  }

  if (!Array.isArray(model.shapes)) {
    return false
  }

  for (const shape of model.shapes) {
    if (!shape.type || !shape.name) {
      return false
    }

    // 验证坐标值有效
    if (shape.type === 'point') {
      if (typeof shape.x !== 'number' || typeof shape.y !== 'number') {
        return false
      }
    }
    // ... 其他类型验证
  }

  return true
}
```

#### 超时配置
```bash
# .env
AI_TIMEOUT=60000  # 60 秒，AI 分析可能需要更长时间
```

### 15.4 测试用例清单

| 测试场景 | 输入 | 预期输出 |
|----------|------|----------|
| 正常三角形图片 | 有效 Base64 图片 | 返回 3 个 point + 3 个 segment |
| 圆形题目 | 含圆形的图片 | 返回 circle 类型的 shape |
| 无效图片 | 损坏的 Base64 | 返回错误，不崩溃 |
| 空图片 | 空字符串 | 返回 400 错误 |
| 超大图片 | >10MB | 返回 413 或自动压缩 |
| 网络超时 | 模拟延迟 >60s | 返回 504 超时错误 |
| AI 返回无效 JSON | 模拟异常响应 | 降级处理，返回文本描述 |

---

## 十六、后端文档补充总结

### 16.1 关键要点

1. **ArkWeb 集成**
   - App 使用 `@ohos.web.webview` 的 Web 组件
   - 通过 `javaScriptProxy` 实现原生与 H5 双向通信
   - 使用 `runJavaScript` 执行 GeoGebra 命令

2. **数据流一致性**
   - 后端返回的 MathModel 必须与 App 端类型定义完全一致
   - shapes 数组中的坐标值必须是有效的 number 类型
   - 建议在后端添加数据验证逻辑

3. **CORS 配置**
   - 开发环境可使用 `origin: '*'`
   - 生产环境建议指定允许的域名
   - 确保 OPTIONS 预检请求正确响应

4. **超时处理**
   - AI 分析可能需要 5-30 秒
   - 建议设置 60 秒超时
   - 添加重试机制提升成功率

### 16.2 实现检查清单

后端开发完成后，确认以下事项：

- [ ] CORS 配置正确
- [ ] `/api/analyze-image` 接口实现
- [ ] `/api/chat` 接口实现
- [ ] MathModel 数据验证
- [ ] 错误处理完善
- [ ] 超时配置合理
- [ ] 日志记录完整
- [ ] 健康检查接口可用
- [ ] Docker 镜像构建成功

App 端验证清单：

- [ ] Mock 模式下画板正常显示
- [ ] 能正确调用后端 API
- [ ] MathModel 解析无错误
- [ ] GeoGebra 命令执行成功
- [ ] 错误提示友好
- [ ] 网络超时有处理

### 16.3 参考资源

- [ArkWeb 官方文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/web-component-overview-V5)
- [Web 组件 API 参考](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-web)
- [Claude API 文档](https://docs.anthropic.com/)
- [OpenAI API 文档](https://platform.openai.com/docs/)

---

**文档结束**

> 本文档包含 Web 后端 API 服务的完整实现规范以及与 HarmonyOS App 端集成的补充说明，可交给 AI 助手或开发者进行实现。
