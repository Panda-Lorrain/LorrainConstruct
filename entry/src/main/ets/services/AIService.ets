/**
 * AI 服务
 * 提供图像识别和对话能力
 */

import http from '@ohos.net.http'

/**
 * ESObject 类型定义
 */
declare type ESObject = Record<string, object | string | number | boolean | null | undefined>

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
 * AI 服务类
 */
export class AIService {
  private static config: AIConfig = {
    baseUrl: 'https://api.example.com',  // 替换为实际 API 地址
    apiKey: '',
    timeout: 30000
  }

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
        return {
          text: result.text as string || '',
          commands: result.commands as string[] || [],
          confidence: result.confidence as number || 0
        }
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
   * @returns AI 回复
   */
  static async chat(message: string, context?: ChatContext): Promise<string> {
    const httpRequest = http.createHttp()

    try {
      const response = await httpRequest.request(
        `${AIService.config.baseUrl}/chat`,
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
        return (result.reply as string) || (result.content as string) || ''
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
    // TODO: 实现图片读取和 Base64 转换
    // 如果是 file:// 开头的本地路径，使用 fs 模块读取
    // 如果已经是 base64，直接返回
    if (imageUri.startsWith('data:')) {
      return imageUri.split(',')[1] || imageUri
    }
    return imageUri
  }
}
