/**
 * AI 服务
 * 提供图像识别和对话能力
 */

import http from '@ohos.net.http'

/**
 * MathModel type import
 */
import { ESObject, MathModel, GeometryShape, ModelMetadata } from '../types'


/**
 * 历史消息接口
 */
interface HistoryMessage {
  role: 'user' | 'assistant'
  content: string
}

/**
 * AI 服务配置
 */
interface AIConfig {
  baseUrl: string
  apiKey: string
  timeout: number
}

/**
 * 图像识别结果
 */
export interface RecognitionResult {
  /** 识别出的文字 */
  text: string
  /** GeoGebra 命令 */
  commands: string[]
  /** 置信度 */
  confidence: number
}

/**
 * 对话上下文
 */
export interface ChatContext {
  /** 历史消息 */
  history: HistoryMessage[]
  /** 当前图形状态（可选） */
  geometryState?: string
}

/**
 * 聊天响应结果
 */
export interface ChatResponse {
  /** 回复文本 */
  reply: string
  /** 几何命令 */
  geometryCommands: string[]
}

/**
 * 图像分析结果
 */
export interface AnalysisResult {
  /** 分析出的文字描述 */
  text: string
  /** 数学模型 */
  model: MathModel
}

/**
 * AI 服务类
 */
export class AIService {
  private static config: AIConfig = {
    baseUrl: 'http://10.0.2.2:8080',  // 模拟器使用 10.0.2.2 访问主机 localhost，真机使用局域网 IP
    apiKey: '',
    timeout: 60000  // 增加超时时间到 60 秒
  }

  /** Mock 模式开关 */
  private static mockMode: boolean = false

  /**
   * 配置服务
   */
  static configure(config: Partial<AIConfig>): void {
    if (config.baseUrl !== undefined) {
      AIService.config.baseUrl = config.baseUrl
    }
    if (config.apiKey !== undefined) {
      AIService.config.apiKey = config.apiKey
    }
    if (config.timeout !== undefined) {
      AIService.config.timeout = config.timeout
    }
  }

  /**
   * 启用/禁用 Mock 模式
   * Mock 模式用于开发测试，无需真实的后端 API
   */
  static enableMockMode(enabled: boolean = true): void {
    AIService.mockMode = enabled
  }

  /**
   * 获取 Mock 分析结果
   */
  private static getMockAnalysis(): AnalysisResult {
    return {
      text: '这是一道关于三角形的题目。已知点A(2,3)、点B(-1,1)、点C(3,-2)，求三角形ABC的面积。',
      model: {
        version: '1.0',
        shapes: [
          { name: 'A', type: 'point', x: 2, y: 3, color: '#FF0000', visible: true },
          { name: 'B', type: 'point', x: -1, y: 1, color: '#00FF00', visible: true },
          { name: 'C', type: 'point', x: 3, y: -2, color: '#0000FF', visible: true },
          { name: 'a', type: 'segment', x1: -1, y1: 1, x2: 3, y2: -2, color: '#000000', visible: true },
          { name: 'b', type: 'segment', x1: 2, y1: 3, x2: 3, y2: -2, color: '#000000', visible: true },
          { name: 'c', type: 'segment', x1: 2, y1: 3, x2: -1, y2: 1, color: '#000000', visible: true }
        ],
        metadata: {
          title: '三角形题目',
          description: '已知三点求三角形面积',
          createdAt: new Date().toISOString()
        }
      } as MathModel
    }
  }

  /**
   * 识别图像中的几何图形
   *
   * @param imageUri - 图片 URI（本地路径或 base64）
   * @returns 识别结果，包含 GeoGebra 命令
   */
  static async recognizeImage(imageUri: string): Promise<RecognitionResult> {
    const httpRequest = http.createHttp()

    try {
      // 读取图片并转为 base64
      const imageBase64 = await AIService.readImageAsBase64(imageUri)

      const response = await httpRequest.request(
        `${AIService.config.baseUrl}/recognize`,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${AIService.config.apiKey}`
          },
          extraData: JSON.stringify({
            image: imageBase64,
            output: 'geogebra'
          }),
          connectTimeout: AIService.config.timeout,
          readTimeout: AIService.config.timeout
        }
      )

      if (response.responseCode === 200) {
        const result: ESObject = JSON.parse(response.result as string) as ESObject
        const recognitionResult: RecognitionResult = {
          text: result.text as string || '',
          commands: result.commands as string[] || [],
          confidence: result.confidence as number || 0
        }
        return recognitionResult
      } else {
        throw new Error(`识别失败: ${response.responseCode}`)
      }
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 发送对话消息
   *
   * @param message - 用户消息
   * @param context - 对话上下文
   * @returns AI 回复（包含回复文本和几何命令）
   */
  static async chat(message: string, context?: ChatContext): Promise<ChatResponse> {
    const httpRequest = http.createHttp()

    try {
      const response = await httpRequest.request(
        `${AIService.config.baseUrl}/api/chat`,
        {
          method: http.RequestMethod.POST,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${AIService.config.apiKey}`
          },
          extraData: JSON.stringify({
            message,
            history: context?.history || [],
            geometryState: context?.geometryState
          }),
          connectTimeout: AIService.config.timeout,
          readTimeout: AIService.config.timeout
        }
      )

      if (response.responseCode === 200) {
        const result: ESObject = JSON.parse(response.result as string) as ESObject
        return {
          reply: (result.reply as string) || (result.content as string) || '',
          geometryCommands: (result.geometryCommands as string[]) || []
        }
      } else {
        throw new Error(`对话失败: ${response.responseCode}`)
      }
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 读取图片为 Base64
   */
  private static async readImageAsBase64(imageUri: string): Promise<string> {
    // 如果已经是 Base64 格式，直接返回
    if (imageUri.startsWith('data:')) {
      return imageUri
    }

    // 动态导入 ImageService 避免循环依赖
    const ImageServiceModule = await import('./ImageService')
    return await ImageServiceModule.ImageService.imageToBase64(imageUri)
  }

  /**
   * 分析图片中的数学题目
   *
   * @param imageUri - 图片 URI（本地路径或 base64）
   * @returns 分析结果，包含文字描述和数学模型
   */
  static async analyzeImage(imageUri: string): Promise<AnalysisResult> {
    // Mock 模式（开发测试用）
    if (AIService.mockMode) {
      await new Promise<void>((resolve: Function) => setTimeout(resolve, 1500))
      return AIService.getMockAnalysis()
    }

    const httpRequest = http.createHttp()

    try {
      const imageBase64 = await AIService.readImageAsBase64(imageUri)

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
        const result: ESObject = JSON.parse(response.result as string) as ESObject
        return {
          text: (result.text as string) || '',
          model: result.model as MathModel
        }
      } else {
        throw new Error(`分析失败: ${response.responseCode}`)
      }
    } finally {
      httpRequest.destroy()
    }
  }

  /**
   * 根据描述生成数学模型
   *
   * @param description - 数学描述文本
   * @returns 生成的数学模型
   */
  static async generateModel(description: string): Promise<MathModel> {
    const shapes: GeometryShape[] = []

    // 根据文本关键词生成几何图形
    if (description.includes('circle') || description.includes('圆')) {
      const circle: GeometryShape = {
        type: 'circle',
        name: 'C1',
        x: 0,
        y: 0,
        radius: 5,
        visible: true,
        color: '#000000'
      } as GeometryShape
      shapes.push(circle)
    }

    if (description.includes('point') || description.includes('点')) {
      const point: GeometryShape = {
        type: 'point',
        name: 'P1',
        x: 0,
        y: 0,
        visible: true,
        color: '#000000'
      } as GeometryShape
      shapes.push(point)
    }

    if (description.includes('line') || description.includes('直线')) {
      const line: GeometryShape = {
        type: 'line',
        name: 'L1',
        x1: 0,
        y1: 0,
        x2: 10,
        y2: 10,
        visible: true,
        color: '#000000'
      } as GeometryShape
      shapes.push(line)
    }

    if (description.includes('polygon') || description.includes('多边形')) {
      const polygon: GeometryShape = {
        type: 'polygon',
        name: 'Poly1',
        points: [
          { x: 0, y: 0 },
          { x: 5, y: 5 },
          { x: 10, y: 0 }
        ],
        visible: true,
        color: '#000000'
      } as GeometryShape
      shapes.push(polygon)
    }

    const metadata: ModelMetadata = {
      title: 'Generated Model',
      description: description,
      createdAt: new Date().toISOString()
    }
    const model: MathModel = {
      version: '1.0',
      shapes,
      metadata: metadata
    }
    return model
  }
}
