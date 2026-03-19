/**
 * GeoGebra WebView 组件
 * 封装 GeoGebra 的交互式几何画板
 */

import webview from '@ohos.web.webview'
import { BridgeService } from '../../services/BridgeService'
import { GGBCommandBuilder } from '../../models/GeometryShape'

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
    showToolBar: true,
    showAlgebraInput: true,
    language: 'zh'
  }

  /** 是否已就绪 */
  @State isReady: boolean = false

  /** 加载中 */
  @State isLoading: boolean = true

  /** 图形变化回调 */
  onGeometryChange?: (data: string) => void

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
            'onGeometryChange',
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

    BridgeService.on('geometryChange', (message) => {
      if (typeof message.data === 'string') {
        this.onGeometryChange?.(message.data)
      }
    })

    BridgeService.on('error', (message) => {
      this.onError?.(String(message.data))
    })
  }

  // ==================== 公开方法 ====================

  /**
   * 添加点
   */
  async addPoint(name: string, x: number, y: number): Promise<void> {
    await this.evalCommand(`${name} = (${x}, ${y})`)
  }

  /**
   * 添加线段
   */
  async addSegment(name: string, p1: string, p2: string): Promise<void> {
    await this.evalCommand(`${name} = Segment(${p1}, ${p2})`)
  }

  /**
   * 添加直线
   */
  async addLine(name: string, p1: string, p2: string): Promise<void> {
    await this.evalCommand(`${name} = Line(${p1}, ${p2})`)
  }

  /**
   * 添加圆（圆心+半径）
   */
  async addCircle(name: string, center: string, radius: number): Promise<void> {
    await this.evalCommand(`${name} = Circle(${center}, ${radius})`)
  }

  /**
   * 添加圆（圆心+过点）
   */
  async addCircleThrough(name: string, center: string, point: string): Promise<void> {
    await this.evalCommand(`${name} = Circle(${center}, ${point})`)
  }

  /**
   * 添加多边形
   */
  async addPolygon(name: string, ...points: string[]): Promise<void> {
    await this.evalCommand(`${name} = Polygon(${points.join(', ')})`)
  }

  /**
   * 添加交点
   */
  async addIntersection(name: string, obj1: string, obj2: string): Promise<void> {
    await this.evalCommand(`${name} = Intersect(${obj1}, ${obj2})`)
  }

  /**
   * 添加中点
   */
  async addMidpoint(name: string, p1: string, p2: string): Promise<void> {
    await this.evalCommand(`${name} = Midpoint(${p1}, ${p2})`)
  }

  /**
   * 执行 GeoGebra 命令
   */
  async evalCommand(command: string): Promise<void> {
    if (!this.isReady) {
      console.warn('GeoGebra 未就绪')
      return
    }
    await BridgeService.evalGGBCommand(this.controller, command)
  }

  /**
   * 批量执行命令
   */
  async evalCommands(commands: string[]): Promise<void> {
    await BridgeService.evalGGBCommands(this.controller, commands)
  }

  /**
   * 使用命令构建器
   */
  async evalBuilder(builder: GGBCommandBuilder): Promise<void> {
    await this.evalCommands(builder.build())
  }

  /**
   * 清空画板
   */
  async clearAll(): Promise<void> {
    await BridgeService.clearAll(this.controller)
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
   * 设置对象颜色
   */
  async setColor(name: string, r: number, g: number, b: number): Promise<void> {
    await this.evalCommand(`SetColor(${name}, ${r}, ${g}, ${b})`)
  }

  /**
   * 显示/隐藏标签
   */
  async showLabel(name: string, show: boolean = true): Promise<void> {
    await this.evalCommand(`ShowLabel(${name}, ${show})`)
  }

  /**
   * 重置视图
   */
  async resetView(): Promise<void> {
    await this.evalCommand('ZoomIn(0, 0, 10, 10)')
  }
}
