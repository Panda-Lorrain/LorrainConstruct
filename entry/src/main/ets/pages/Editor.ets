/**
 * 几何图形编辑器 - 主页面
 * Phase 1: 基础画板框架
 * Phase 2: 图形绘制（进行中）
 *
 * 功能：
 * 1. Canvas 画板基础框架
 * 2. 网格绘制
 * 3. 坐标轴显示
 * 4. 基本缩放和平移
 * 5. 工具选择
 * 6. 图形绘制（点、线、圆、矩形）
 */

import { Toolbar } from '../components/editor/Toolbar'
import { ControlPanel } from '../components/editor/ControlPanel'
import { ToolPalette } from '../components/editor/ToolPalette'
import { CanvasHelper } from '../utils/CanvasHelper'
import { Coordinate } from '../utils/Coordinate'
import { AppConstants, ColorConstants } from '../constants'
import { Shape } from '../models'

@Entry
@Component
struct Editor {
  // ========== 变换状态 ==========
  @State zoomScale: number = 1.0        // 缩放比例
  @State offsetX: number = 0            // X 轴平移
  @State offsetY: number = 0            // Y 轴平移

  // ========== 工具状态 ==========
  @State showGrid: boolean = true        // 是否显示网格
  @State gridSize: number = 20            // 网格间距
  @State currentTool: string = 'select'  // 当前选中的工具
  @State shapes: Shape[] = []             // 图形列表（临时）

  // ========== 画板尺寸 ==========
  private canvasWidth: number = 0
  private canvasHeight: number = 0

  build() {
    Column() {
      // 顶部工具栏
      Toolbar({
        currentTool: this.currentTool,
        onToolChange: (tool) => this.handleToolChange(tool)
      })

      // 工具选择面板
      ToolPalette({
        currentTool: this.currentTool,
        onToolChange: (tool) => this.handleToolChange(tool)
      })

      // 画板区域
      Stack() {
        // Canvas 画板
        Canvas(this.canvasContext)
          .width('100%')
          .height('100%')
          .onReady(() => {
            this.initCanvas()
          })
          .onAreaChange((area: Area) => {
            this.canvasWidth = area.width as number
            this.canvasHeight = area.height as number
            this.render()
          })
          // 缩放手势：双指捏合
          .gesture(
            PinchGesture({ fingers: 2 })
              .onActionUpdate((event: PinchGestureEvent) => {
                this.handleZoom(event.scale)
              })
          )
          // 拖拽手势：单指拖拽平移画板
          .gesture(
            PanGesture({ direction: PanDirection.All })
              .onActionUpdate((event: GestureEvent) => {
                this.handlePan(event.offsetX, event.offsetY)
              })
          )
      }
      .layoutWeight(1)
      .backgroundColor(ColorConstants.BG_PRIMARY)

      // 底部控制栏
      ControlPanel({
        showGrid: this.showGrid,
        zoomScale: this.zoomScale,
        onGridToggle: () => this.handleGridToggle(),
        onZoomIn: () => this.changeZoom(1.2),
        onZoomOut: () => this.changeZoom(0.8),
        onFitToScreen: () => this.fitToScreen(),
        onResetView: () => this.resetView()
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorConstants.BG_PRIMARY)
  }

  // ========== 画板 Canvas ==========
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D()

  /**
   * 初始化 Canvas
   */
  private initCanvas(): void {
    CanvasHelper.clearAndFillBackground(
      this.canvasContext,
      this.canvasWidth,
      this.canvasHeight,
      ColorConstants.BG_PRIMARY
    )
  }

  /**
   * 主渲染方法
   */
  private render(): void {
    // 1. 清空并填充背景
    CanvasHelper.clearAndFillBackground(
      this.canvasContext,
      this.canvasWidth,
      this.canvasHeight
    )

    // 2. 绘制网格（如果启用）
    if (this.showGrid) {
      CanvasHelper.drawGrid(
        this.canvasContext,
        this.canvasWidth,
        this.canvasHeight,
        this.gridSize,
        this.zoomScale,
        this.offsetX,
        this.offsetY
      )
    }

    // 3. 绘制坐标轴
    CanvasHelper.drawCoordinateAxes(
      this.canvasContext,
      this.canvasWidth,
      this.canvasHeight
    )
  }

  /**
   * 处理网格开关
   */
  private handleGridToggle(): void {
    this.showGrid = !this.showGrid
    this.render()
  }

  /**
   * 处理缩放
   */
  private handleZoom(scaleFactor: number): void {
    const newScale = this.zoomScale * scaleFactor
    // 限制缩放范围：0.1x 到 10x
    this.zoomScale = Math.max(0.1, Math.min(10, newScale))
    this.render()
  }

  /**
   * 改变缩放
   */
  private changeZoom(factor: number): void {
    this.handleZoom(factor)
  }

  /**
   * 适应屏幕
   */
  private fitToScreen(): void {
    this.zoomScale = 1.0
    this.offsetX = 0
    this.offsetY = 0
    this.render()
  }

  /**
   * 处理拖拽平移
   */
  private handlePan(deltaX: number, deltaY: number): void {
    this.offsetX += deltaX
    this.offsetY += deltaY
    this.render()
  }

  /**
   * 重置视图
   */
  private resetView(): void {
    this.fitToScreen()
  }

  /**
   * 处理工具切换
   */
  private handleToolChange(tool: string): void {
    this.currentTool = tool
  }
}
