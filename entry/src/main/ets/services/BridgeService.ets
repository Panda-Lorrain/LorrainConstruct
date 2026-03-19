/**
 * 原生与 WebView 桥接服务
 * 处理 ArkTS 与 JavaScript 之间的通信
 */

import webview from '@ohos.web.webview'

/**
 * ESObject 类型定义（用于替代 any）
 */
declare type ESObject = Record<string, object | string | number | boolean | null | undefined>

/**
 * 桥接消息类型
 */
export type BridgeMessageType = 'geometryChange' | 'export' | 'error' | 'ready'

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
  onGeometryChange: (data: string) => void
  onExport: (data: string) => void
  onError: (error: string) => void
  onReady: () => void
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
        }
        BridgeService.emit(type, message)
      },

      /**
       * 几何图形变化
       */
      onGeometryChange: (data: string) => {
        BridgeService.emit('geometryChange', {
          type: 'geometryChange',
          data: BridgeService.parseData(data),
          timestamp: Date.now()
        })
      },

      /**
       * 导出请求
       */
      onExport: (data: string) => {
        BridgeService.emit('export', {
          type: 'export',
          data,
          timestamp: Date.now()
        })
      },

      /**
       * 错误报告
       */
      onError: (error: string) => {
        BridgeService.emit('error', {
          type: 'error',
          data: error,
          timestamp: Date.now()
        })
      },

      /**
       * GeoGebra 就绪
       */
      onReady: () => {
        BridgeService.emit('ready', {
          type: 'ready',
          timestamp: Date.now()
        })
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
   * 注入 GeoGebra 命令
   */
  static async evalGGBCommand(
    webController: webview.WebviewController,
    command: string
  ): Promise<string> {
    return await BridgeService.callJS(webController, 'ggbApplet.evalCommand', command)
  }

  /**
   * 批量注入 GeoGebra 命令
   */
  static async evalGGBCommands(
    webController: webview.WebviewController,
    commands: string[]
  ): Promise<void> {
    for (const cmd of commands) {
      await BridgeService.evalGGBCommand(webController, cmd)
    }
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
   * 清空画板
   */
  static async clearAll(
    webController: webview.WebviewController
  ): Promise<string> {
    return await BridgeService.callJS(webController, 'ggbApplet.refresh')
  }
}
