/**
 * 原生与 WebView 桥接服务
 * 处理 ArkTS 与 JavaScript 之间的通信
 */

import webview from '@ohos.web.webview'

/**
 * ESObject type import
 */
import { ESObject, MathModel, GeometryShape } from '../types'

/**
 * 桥接消息类型
 */
export type BridgeMessageType = 'export' | 'error' | 'ready' | 'modelImport' | 'modelExport'


/**
 * 桥接错误类型
 */
export interface BridgeError {
  code: string
  message: string
  details?: Record<string, string | number | boolean | object | null>
}

/**
 * 桥接消息
 */
export interface BridgeMessage {
  type: BridgeMessageType
  data?: string | ESObject
  timestamp: number
}

/**
 * 桥接回调类型
 */
export type BridgeCallback = (message: BridgeMessage) => void

/**
 * 桥接对象接口
 */
interface BridgeObject {
  onMessage: (type: BridgeMessageType, data: string) => void
  onExport: (data: string) => void
  onError: (error: string) => void
  onReady: () => void
  onModelImport: (data: string) => void
  onModelExport: (data: string) => void
}

/**
 * 桥接服务类
 */
export class BridgeService {
  private static callbacks: Map<BridgeMessageType, BridgeCallback[]> = new Map()

  /**
   * 注册原生方法供 WebView 调用
   *
   * @param webController - WebView 控制器
   * @returns 桥接对象
   */
  static createBridge(webController: webview.WebviewController): BridgeObject {
    return {
      /**
       * 接收来自 WebView 的消息
       */
      onMessage: (type: BridgeMessageType, data: string) => {
        const message: BridgeMessage = {
          type,
          data: BridgeService.parseData(data),
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit(type, message)
      },

      /**
       * 导出请求
       */
      onExport: (data: string) => {
        const exportMsg: BridgeMessage = {
          type: 'export',
          data,
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit('export', exportMsg)
      },

      /**
       * 错误报告
       */
      onError: (error: string) => {
        const errorMsg: BridgeMessage = {
          type: 'error',
          data: error,
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit('error', errorMsg)
      },

      /**
       * GeoGebra 就绪
       */
      onReady: () => {
        const readyMsg: BridgeMessage = {
          type: 'ready',
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit('ready', readyMsg)
      },

      /**
       * 模型导入
       */
      onModelImport: (data: string) => {
        const importMsg: BridgeMessage = {
          type: 'modelImport',
          data: BridgeService.parseData(data),
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit('modelImport', importMsg)
      },

      /**
       * 模型导出
       */
      onModelExport: (data: string) => {
        const exportMsg: BridgeMessage = {
          type: 'modelExport',
          data,
          timestamp: Date.now()
        } as BridgeMessage
        BridgeService.emit('modelExport', exportMsg)
      }
    }
  }

  /**
   * 监听消息
   */
  static on(type: BridgeMessageType, callback: BridgeCallback): void {
    if (!BridgeService.callbacks.has(type)) {
      BridgeService.callbacks.set(type, [])
    }
    BridgeService.callbacks.get(type)?.push(callback)
  }

  /**
   * 取消监听
   */
  static off(type: BridgeMessageType, callback?: BridgeCallback): void {
    if (!callback) {
      BridgeService.callbacks.delete(type)
    } else {
      const callbacks = BridgeService.callbacks.get(type)
      if (callbacks) {
        const index = callbacks.indexOf(callback)
        if (index > -1) {
          callbacks.splice(index, 1)
        }
      }
    }
  }

  /**
   * 触发消息
   */
  private static emit(type: BridgeMessageType, message: BridgeMessage): void {
    const callbacks = BridgeService.callbacks.get(type)
    if (callbacks) {
      callbacks.forEach(cb => cb(message))
    }
  }

  /**
   * 解析数据
   */
  private static parseData(data: string): string | ESObject {
    try {
      return JSON.parse(data) as ESObject
    } catch {
      return data
    }
  }

  /**
   * 调用 WebView 中的 JavaScript 方法
   *
   * @param webController - WebView 控制器
   * @param method - 方法名
   * @param args - 参数
   * @returns 执行结果
   */
  static async callJS(
    webController: webview.WebviewController,
    method: string,
    ...args: (string | number | boolean | ESObject)[]
  ): Promise<string> {
    const argsStr = args.map(arg => {
      if (typeof arg === 'string') {
        return `'${arg}'`
      }
      return JSON.stringify(arg)
    }).join(', ')

    const script = `${method}(${argsStr})`
    return await webController.runJavaScript(script)
  }

  /**
   * 获取 GeoGebra Base64 数据
   */
  static async getGGBBase64(
    webController: webview.WebviewController
  ): Promise<string> {
    return await BridgeService.callJS(webController, 'ggbApplet.getBase64')
  }

  /**
   * 设置 GeoGebra Base64 数据
   */
  static async setGGBBase64(
    webController: webview.WebviewController,
    base64: string
  ): Promise<string> {
    return await BridgeService.callJS(webController, 'ggbApplet.setBase64', base64)
  }

  /**
   * 验证数学模型格式
   */
  static validateModel(data: MathModel | object | null): boolean {
    if (typeof data !== 'object' || data === null) {
      return false
    }

    const model = data as Record<string, string | number | boolean | object | null>

    if (!model.version || typeof model.version !== 'string') {
      return false
    }

    if (!Array.isArray(model.shapes)) {
      return false
    }

    // 验证每个形状
    const shapes = model.shapes as (GeometryShape | string | number | boolean | null)[]
    for (const shape of shapes) {
      if (typeof shape !== 'object' || shape === null) {
        return false
      }

      const shapeObj = shape as GeometryShape

      if (!shapeObj.type || !shapeObj.name) {
        return false
      }

      // 验证不同形状类型的必需字段
      switch (shapeObj.type) {
        case 'point':
          if (typeof shapeObj.x !== 'number' || typeof shapeObj.y !== 'number') {
            return false
          }
          break
        case 'line':
          if (!shapeObj.x1 || !shapeObj.y1 || !shapeObj.x2 || !shapeObj.y2) {
            return false
          }
          break
        case 'circle':
          if (!shapeObj.x || !shapeObj.y || typeof shapeObj.radius !== 'number') {
            return false
          }
          break
        case 'polygon':
          if (!shapeObj.points || !Array.isArray(shapeObj.points) || shapeObj.points.length < 3) {
            return false
          }
          break
      }
    }

    return true
  }

  /**
   * 导出模型数据为 XML 格式
   */
  static modelToXML(model: MathModel): string {
    let xml = `<?xml version="1.0" encoding="UTF-8"?>
<mathModel version="${model.version}">
  <shapes>`

    for (const shape of model.shapes) {
      xml += `\n    <${shape.type} name="${shape.name}"`

      switch (shape.type) {
        case 'point':
          xml += ` x="${shape.x}" y="${shape.y}"`
          break
        case 'line':
          xml += ` x1="${shape.x1}" y1="${shape.y1}" x2="${shape.x2}" y2="${shape.y2}"`
          break
        case 'circle':
          xml += ` x="${shape.x}" y="${shape.y}" radius="${shape.radius}"`
          break
        case 'polygon':
          const points = shape.points!.map(p => `${p.x},${p.y}`).join(' ')
          xml += ` points="${points}"`
          break
      }

      if (shape.visible !== undefined) {
        xml += ` visible="${shape.visible}"`
      }
      if (shape.color) {
        xml += ` color="${shape.color}"`
      }

      xml += ' />'
    }

    xml += `
  </shapes>
`

    if (model.metadata) {
      xml += '  <metadata>'
      if (model.metadata.title) {
        xml += `\n    <title>${model.metadata.title}</title>`
      }
      if (model.metadata.description) {
        xml += `\n    <description>${model.metadata.description}</description>`
      }
      xml += '\n  </metadata>'
    }

    xml += '</mathModel>'
    return xml
  }

  /**
   * 导出模型数据为 JSON 格式
   */
  static modelToJSON(model: MathModel): string {
    return JSON.stringify(model, null, 2)
  }

  /**
   * 将模型转换为 GeoGebra 命令数组
   */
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
        case 'circle':
          cmd = `${shape.name} = Circle((${shape.x}, ${shape.y}), ${shape.radius})`
          break
        case 'polygon':
          const points = shape.points!.map(p => `(${p.x}, ${p.y})`).join(', ')
          cmd = `${shape.name} = Polygon(${points})`
          break
      }

      if (cmd) {
        commands.push(cmd)
      }
    }

    return commands
  }
}
