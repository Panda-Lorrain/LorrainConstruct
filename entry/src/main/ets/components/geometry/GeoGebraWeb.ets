/**
 * GeoGebra WebView 组件
 * 封装 GeoGebra 的交互式几何画板
 */

import webview from '@ohos.web.webview'
import { BridgeService } from '../../services/BridgeService'

/**
 * GeoGebra 配置
 */
export interface GeoGebraConfig {
  /** 是否显示工具栏 */
  showToolBar?: boolean
  /** 是否显示代数输入框 */
  showAlgebraInput?: boolean
  /** 是否显示重置按钮 */
  enableReset?: boolean
  /** 语言 */
  language?: string
  /** 画布宽度 */
  width?: number
  /** 画布高度 */
  height?: number
}

/**
 * GeoGebra WebView 组件
 */
@Component
export struct GeoGebraWeb {
  /** WebView 控制器 */
  controller: webview.WebviewController = new webview.WebviewController()

  /** 配置 */
  @Prop config: GeoGebraConfig = {
    showToolBar: false,
    showAlgebraInput: false,
    language: 'zh'
  }

  /** 初始命令列表 */
  @Prop initialCommands: string[] = []

  /** 命令是否已执行 */
  @State commandsExecuted: boolean = false

  /** 是否已就绪 */
  @State isReady: boolean = false

  /** 加载中 */
  @State isLoading: boolean = true

  /** 就绪回调 */
  onReady?: () => void

  /** 错误回调 */
  onError?: (error: string) => void

  build() {
    Stack() {
      // WebView
      Web({
        src: $rawfile('geogebra/index.html'),
        controller: this.controller
      })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .cacheMode(CacheMode.Default)
        .darkMode(WebDarkMode.Auto)
        .backgroundColor('#1a1a2e')
        .onPageEnd(() => {
          this.isLoading = false
        })
        .onErrorReceive((event) => {
          this.onError?.(event?.error.getErrorInfo() || '加载失败')
        })
        .javaScriptProxy({
          controller: this.controller,
          object: BridgeService.createBridge(this.controller),
          name: 'nativeBridge',
          methodList: [
            'onMessage',
            'onExport',
            'onError',
            'onReady'
          ]
        })

      // 加载指示器
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#4ecca3')
          Text('加载画板...')
            .fontSize(14)
            .fontColor('#9E9E9E')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#1a1a2e')
      }
    }
    .width('100%')
    .height('100%')
    .onAppear(() => {
      this.initBridge()
      // 如果有初始命令，在就绪后执行
      if (this.initialCommands.length > 0) {
        this.executeInitialCommands()
      }
    })
  }

  /**
   * 初始化桥接监听
   */
  private initBridge(): void {
    BridgeService.on('ready', () => {
      this.isReady = true
      this.onReady?.()
    })

    BridgeService.on('error', (message) => {
      this.onError?.(String(message.data))
    })
  }

  /**
   * 执行初始命令
   */
  private async executeInitialCommands(): Promise<void> {
    // 等待 WebView 就绪
    while (!this.isReady) {
      await new Promise<void>(resolve => setTimeout(resolve, 100))
    }

    try {
      // 批量执行命令
      for (const cmd of this.initialCommands) {
        await this.evalCommand(cmd)
        // 添加小延迟避免过快
        await new Promise<void>(resolve => setTimeout(resolve, 50))
      }
      this.commandsExecuted = true
    } catch (error) {
      console.error('执行初始命令失败:', error)
      this.onError?.(`命令执行失败: ${error}`)
    }
  }

  // ==================== 公开方法 (View-Only) ====================

  /**
   * 执行 GeoGebra 命令 - 仅用于初始化模型
   */
  private async evalCommand(command: string): Promise<void> {
    if (!this.isReady) {
      console.warn('GeoGebra 未就绪')
      return
    }
    await BridgeService.callJS(this.controller, 'evalCommand', command)
  }

  /**
   * 导出 GGB Base64
   */
  async exportGGB(): Promise<string> {
    return await BridgeService.getGGBBase64(this.controller)
  }

  /**
   * 导入 GGB Base64
   */
  async importGGB(base64: string): Promise<void> {
    await BridgeService.setGGBBase64(this.controller, base64)
  }

  /**
   * 重置视图
   */
  async resetView(): Promise<void> {
    await this.evalCommand('ZoomIn(0, 0, 10, 10)')
  }
}
