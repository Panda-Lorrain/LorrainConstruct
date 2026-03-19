/**
 * 数学模型服务
 * 负责解析、转换和管理数学模型数据
 */

import { BridgeService } from './BridgeService'
import { Coords, ESObject, MathModel, GeometryShape, ModelMetadata } from '../types/index'
import common from '@ohos.app.ability.common'
import fileIo from '@ohos.fileio'
import prompt from '@ohos.prompt'
import util from '@ohos.util'
import pasteboard from '@ohos.pasteboard'
import preferences from '@ohos.data.preferences'
import webview from '@ohos.web.webview'

/**
 * 模型格式类型
 */
export type ModelFormat = 'xml' | 'json' | 'ggb'

/**
 * 模型导入选项
 */
export interface ImportOptions {
  format?: ModelFormat
  merge?: boolean  // 是否合并到现有模型
  validate?: boolean  // 是否验证模型
}

/**
 * 模型导出选项
 */
export interface ExportOptions {
  format: ModelFormat
  filename?: string
  includeMetadata?: boolean
}


/**
 * 数学模型服务类
 */
export class MathModelService {
  /**
   * 解析数学模型数据
   *
   * @param data - 模型数据（字符串或对象）
   * @returns Promise<MathModel>
   */
  static async parseModel(data: string | ESObject): Promise<MathModel> {
    let parsedData: ESObject | MathModel

    if (typeof data === 'string') {
      // 尝试解析为 JSON
      try {
        parsedData = JSON.parse(data) as ESObject
      } catch {
        // 尝试解析为 XML
        parsedData = MathModelService.parseXML(data)
      }
    } else {
      parsedData = data
    }

    // 验证模型格式
    if (!BridgeService.validateModel(parsedData)) {
      throw new Error('Invalid math model format')
    }

    return parsedData as MathModel
  }

  /**
   * 解析 XML 格式的数学模型
   */
  private static parseXML(xmlString: string): MathModel {
    // Manual XML parsing without DOMParser
    const metadata: ModelMetadata = {
      title: MathModelService.extractXMLValue(xmlString, 'title') || 'Untitled',
      description: MathModelService.extractXMLValue(xmlString, 'description') || ''
    }
    const model: MathModel = {
      version: '1.0',
      shapes: [],
      metadata: metadata
    }

    // Parse shapes using regex
    const shapePattern = /<(\w+)\s+([^>]*)\/>/g
    let match: RegExpExecArray | null
    while ((match = shapePattern.exec(xmlString)) !== null) {
      const type = match[1].toLowerCase()
      const attrs = MathModelService.parseAttributes(match[2])
      const name = attrs.name || ''

      switch (type) {
        case 'point':
          const x = parseFloat(attrs.x || '0')
          const y = parseFloat(attrs.y || '0')
          model.shapes.push({
            type: 'point',
            name,
            x,
            y,
            visible: attrs.visible !== 'false'
          })
          break

        case 'line':
          const x1 = parseFloat(attrs.x1 || '0')
          const y1 = parseFloat(attrs.y1 || '0')
          const x2 = parseFloat(attrs.x2 || '0')
          const y2 = parseFloat(attrs.y2 || '0')
          model.shapes.push({
            type: 'line',
            name,
            x1,
            y1,
            x2,
            y2,
            visible: attrs.visible !== 'false'
          })
          break

        case 'circle':
          const cx = parseFloat(attrs.x || '0')
          const cy = parseFloat(attrs.y || '0')
          const radius = parseFloat(attrs.radius || '0')
          model.shapes.push({
            type: 'circle',
            name,
            x: cx,
            y: cy,
            radius,
            visible: attrs.visible !== 'false'
          })
          break

        case 'polygon':
          const points = attrs.points
          if (points) {
            const pointArray: Coords[] = points.split(' ').map(p => {
              const coords = p.split(',').map(Number)
              const point: Coords = { x: coords[0], y: coords[1] }
              return point
            })
            model.shapes.push({
              type: 'polygon',
              name,
              points: pointArray,
              visible: attrs.visible !== 'false'
            })
          }
          break
      }
    }

    return model
  }

  /**
   * Extract XML value by tag name
   */
  private static extractXMLValue(xml: string, tag: string): string | null {
    const pattern = new RegExp(`<${tag}>([^<]*)</${tag}>`)
    const match = xml.match(pattern)
    return match ? match[1] : null
  }

  /**
   * Parse XML attributes string
   */
  private static parseAttributes(attrString: string): Record<string, string> {
    const attrs: Record<string, string> = {}
    const pattern = /(\w+)="([^"]*)"/g
    let match: RegExpExecArray | null
    while ((match = pattern.exec(attrString)) !== null) {
      attrs[match[1]] = match[2]
    }
    return attrs
  }

  /**
   * 验证模型格式
   */
  static validateModel(data: ESObject | MathModel): boolean {
    return BridgeService.validateModel(data)
  }

  /**
   * 转换为 GeoGebra 命令
   */
  static toGGBCommands(shapes: GeometryShape[]): string[] {
    return BridgeService.modelToGGBCommands({ version: '1.0', shapes })
  }

  /**
   * 从文件导入数学模型
   *
   * @param fileUri - 文件 URI
   * @param options - 导入选项
   * @returns Promise<MathModel>
   */
  static async importFromFile(
    fileUri: string,
    options: ImportOptions = {}
  ): Promise<MathModel> {
    try {
      // 读取文件内容
      const fd = fileIo.openSync(fileUri, 0o0) // READ_ONLY
      const stat = fileIo.statSync(fileUri)
      const buffer = new ArrayBuffer(stat.size)
      fileIo.readSync(fd, buffer)
      fileIo.closeSync(fd)

      const textDecoder = util.TextDecoder.create('utf-8')
      const content = textDecoder.decodeToString(new Uint8Array(buffer))

      // 根据文件扩展名判断格式
      const format = MathModelService.detectFormat(fileUri) || (options.format || 'json')

      // 解析模型
      let model: MathModel
      if (format === 'xml') {
        model = MathModelService.parseXML(content)
      } else {
        model = await MathModelService.parseModel(content)
      }

      // 验证模型
      if (options.validate !== false && !MathModelService.validateModel(model)) {
        throw new Error('Model validation failed')
      }

      return model
    } catch (error) {
      console.error('Failed to import model:', error)
      throw new Error(`Import failed: ${error instanceof Error ? error.message : 'Unknown error'}`)
    }
  }

  /**
   * 从剪贴板导入数学模型
   *
   * @param options - 导入选项
   * @returns Promise<MathModel>
   */
  static async importFromClipboard(options: ImportOptions = {}): Promise<MathModel> {
    try {
      // 从剪贴板获取文本
      const pasteData = await pasteboard.getSystemPasteboard().getData()
      const content = pasteData.getPrimaryText() || ''
      return await MathModelService.parseModel(content)
    } catch (error) {
      console.error('Failed to import from clipboard:', error)
      throw new Error(`Clipboard import failed: ${error instanceof Error ? error.message : 'Unknown error'}`)
    }
  }

  /**
   * 检测文件格式
   */
  private static detectFormat(filename: string): ModelFormat | null {
    const ext = filename.split('.').pop()?.toLowerCase()
    switch (ext) {
      case 'xml': return 'xml'
      case 'json': return 'json'
      case 'ggb': return 'ggb'
      default: return null
    }
  }

  /**
   * 批量导入到 WebView
   */
  static async importToWebView(
    context: common.UIAbilityContext,
    webController: webview.WebviewController,
    shapes: GeometryShape[]
  ): Promise<void> {
    // 检查 WebView 控制器
    if (!webController) {
      throw new Error('WebView controller is required')
    }

    // 转换为命令
    const commands = MathModelService.toGGBCommands(shapes)

    // 批量执行命令 (逐个执行以避免过快)
    for (const cmd of commands) {
      await BridgeService.callJS(webController, 'evalCommand', cmd)
      // 添加小延迟
      await new Promise<void>(resolve => setTimeout(resolve, 50))
    }
  }

  /**
   * 导出模型为文件
   *
   * @param model - 数学模型
   * @param options - 导出选项
   * @param context - 上下文
   * @returns Promise<string> - 导出文件的 URI
   */
  static async exportToFile(
    model: MathModel,
    options: ExportOptions,
    context: common.UIAbilityContext
  ): Promise<string> {
    let content: string
    let extension: string

    switch (options.format) {
      case 'xml':
        content = BridgeService.modelToXML(model)
        extension = 'xml'
        break
      case 'json':
        content = BridgeService.modelToJSON(model)
        extension = 'json'
        break
      case 'ggb':
        content = await MathModelService.exportToGGB(model, context)
        extension = 'ggb'
        break
      default:
        throw new Error(`Unsupported format: ${options.format}`)
    }

    // 生成文件名
    const filename = options.filename || `model_${Date.now()}.${extension}`
    const fileUri = MathModelService.getFileUri(context, filename)

    // 写入文件
    try {
      const fd = fileIo.openSync(fileUri, 0o2 | 0o100) // READ_WRITE | CREATE
      const textEncoder: util.TextEncoder = util.TextEncoder.create()
      const buffer: Uint8Array = textEncoder.encode(content)
      fileIo.writeSync(fd, buffer)
      fileIo.closeSync(fd)

      // 通知用户
      prompt.showToast({
        message: `Model exported to ${filename}`,
        duration: 3000
      })

      return fileUri
    } catch (error) {
      console.error('Failed to export model:', error)
      throw new Error(`Export failed: ${error instanceof Error ? error.message : 'Unknown error'}`)
    }
  }

  /**
   * 导出为 GGB 格式
   */
  private static async exportToGGB(model: MathModel, context: common.UIAbilityContext): Promise<string> {
    // 这里需要与 WebView 交互获取 GGB 格式
    // 实际实现需要在 WebView 中执行 ggbApplet.getBase64()
    // 返回 Base64 编码的 GGB 数据
    throw new Error('GGB export not implemented yet')
  }

  /**
   * 获取文件 URI
   */
  private static getFileUri(context: common.UIAbilityContext, filename: string): string {
    const dir = context.filesDir
    return `${dir}/${filename}`
  }

  
  private static preferencesMap: Map<string, preferences.Preferences> = new Map()

  private static async getPreferences(context: common.UIAbilityContext): Promise<preferences.Preferences> {
    if (!MathModelService.preferencesMap.has('default')) {
      const prefs = await preferences.getPreferences(context, 'math_model_cache')
      MathModelService.preferencesMap.set('default', prefs)
    }
    return MathModelService.preferencesMap.get('default')!
  }

  /**
   * 创建导出选项
   */
  static createExportOptions(format: ModelFormat, filename: string, includeMetadata: boolean = true): ExportOptions {
    return {
      format,
      filename,
      includeMetadata
    } as ExportOptions
  }

  /**
   * 创建空模型
   */
  static createEmptyModel(title: string = '未命名模型'): MathModel {
    const metadata: ModelMetadata = {
      title: title,
      description: '',
      createdAt: new Date().toISOString()
    }
    const model: MathModel = {
      version: '1.0',
      shapes: [],
      metadata: metadata
    }
    return model
  }

  /**
   * 创建模型缓存
   */
  static async createModelCache(model: MathModel, key: string, context: common.UIAbilityContext): Promise<void> {
    const prefs = await MathModelService.getPreferences(context)
    await prefs.put(`math_model_${key}`, JSON.stringify(model))
    await prefs.flush()
  }

  /**
   * 获取缓存的模型
   */
  static async getCachedModel(key: string, context: common.UIAbilityContext): Promise<MathModel | null> {
    const prefs = await MathModelService.getPreferences(context)
    const cached = await prefs.get(`math_model_${key}`, '') as string
    return cached ? JSON.parse(cached) : null
  }

  /**
   * 清除模型缓存
   */
  static async clearModelCache(key?: string, context?: common.UIAbilityContext): Promise<void> {
    if (!context) return
    const prefs = await MathModelService.getPreferences(context)
    if (key) {
      await prefs.delete(`math_model_${key}`)
    } else {
      // Clear all model cache keys - need to track them
      await prefs.clear()
    }
    await prefs.flush()
  }
}