/**
 * 几何图形编辑器 - 主页面
 * Phase 1: 基础画板框架
 *
 * 功能：
 * 1. Canvas 画板基础框架
 * 2. 网格绘制
 * 3. 坐标轴显示
 * 4. 基本缩放和平移
 *
 */

// ========== 类型定义 ==========
/**
 * 坐标类型
 */
interface Coords {
  x: number
  y: number
}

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

  // ========== 画板尺寸 ==========
  private canvasWidth: number = 0
  private canvasHeight: number = 0

  build() {
    Column() {
      // 顶部工具栏
      this.Toolbar()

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
              .onActionStart(() => {
                // 可以在这里添加开始缩放的逻辑
              })
              .onActionUpdate((event: PinchGestureEvent) => {
                this.handleZoom(event.scale)
              })
              .onActionEnd(() => {
                // 可以在这里添加缩放结束的处理
              })
          )
          // 拖拽手势：单指拖拽平移画板
          .gesture(
            PanGesture({ direction: PanDirection.All })
              .onActionStart(() => {
                // 可以在这里添加开始拖拽的逻辑
              })
              .onActionUpdate((event: GestureEvent) => {
                this.handlePan(event.offsetX, event.offsetY)
              })
              .onActionEnd(() => {
                // 可以在这里添加拖拽结束的处理
              })
          )
      }
      .layoutWeight(1)
      .backgroundColor('#FFFFFF')

      // 底部控制栏
      this.ControlPanel()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  // ========== 画板 Canvas ==========
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D()

  /**
   * 初始化 Canvas
   * 思路：设置画板基本属性，准备渲染环境
   */
  private initCanvas(): void {
    // 初始化画布
    this.canvasContext.fillStyle = '#FFFFFF'
    this.canvasContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight)
  }

  /**
   * 主渲染方法
   * 思路：
   * 1. 清空画布
   * 2. 应用缩放和平移
   * 3. 绘制网格（如果启用）
   * 4. 绘制坐标轴（如果启用）
   */
  private render(): void {
    // 1. 清空画布
    this.canvasContext.clearRect(0, 0, this.canvasWidth, this.canvasHeight)

    // 2. 填充背景
    this.canvasContext.fillStyle = '#FFFFFF'
    this.canvasContext.fillRect(0, 0, this.canvasWidth, this.canvasHeight)

    // 3. 绘制网格（如果启用）
    if (this.showGrid) {
      this.drawGrid()
    }

    // 4. 绘制坐标轴（如果启用）
    this.drawCoordinateAxes()
  }

  /**
   * 绘制网格
   * 思路：
   * 1. 计算网格间距（考虑缩放）
   * 2. 绘制纵向网格线
   * 3. 绘制横向网格线
   */
  private drawGrid(): void {
    const ctx = this.canvasContext
    const step = this.gridSize * this.zoomScale

    // 计算网格起始偏移（实现网格随画板平移）
    const startX = (this.canvasWidth / 2 + this.offsetX * this.zoomScale) % step
    const startY = (this.canvasHeight / 2 + this.offsetY * this.zoomScale) % step

    ctx.strokeStyle = '#E5E7EB'
    ctx.lineWidth = 0.5

    // 绘制纵向网格线
    ctx.beginPath()
    for (let x = startX; x < this.canvasWidth; x += step) {
      ctx.moveTo(x, 0)
      ctx.lineTo(x, this.canvasHeight)
    }
    ctx.stroke()

    // 绘制横向网格线
    ctx.beginPath()
    for (let y = startY; y < this.canvasHeight; y += step) {
      ctx.moveTo(0, y)
      ctx.lineTo(this.canvasWidth, y)
    }
    ctx.stroke()
  }

  /**
   * 绘制坐标轴
   * 思路：
   * 1. 找到画布中心点
   * 2. 绘制 X 轴和 Y 轴
   * 3. 添加原点标记
   */
  private drawCoordinateAxes(): void {
    const ctx = this.canvasContext
    const centerX = this.canvasWidth / 2
    const centerY = this.canvasHeight / 2

    ctx.strokeStyle = '#020204'
    ctx.lineWidth = 1

    // 绘制 X 轴
    ctx.beginPath()
    ctx.moveTo(0, centerY)
    ctx.lineTo(this.canvasWidth, centerY)
    ctx.stroke()

    // 绘制 Y 轴
    ctx.beginPath()
    ctx.moveTo(centerX, 0)
    ctx.lineTo(centerX, this.canvasHeight)
    ctx.stroke()

    // 绘制原点
    ctx.fillStyle = '#020204'
    ctx.beginPath()
    ctx.arc(centerX, centerY, 4, 0, 2 * Math.PI)
    ctx.fill()
  }

  /**
   * 坐标转换：画板坐标 -> 屏幕坐标
   * 思路：
   * 1. 将画板坐标转换为相对于中心的偏移
   * 2. 应用缩放
   * 3. 加上画布中心偏移
   */
  private toScreenCoords(canvasX: number, canvasY: number): Coords {
    const centerX = this.canvasWidth / 2
    const centerY = this.canvasHeight / 2
    return {
      x: (canvasX + this.offsetX) * this.zoomScale + centerX,
      y: (canvasY + this.offsetY) * this.zoomScale + centerY
    }
  }

  /**
   * 坐标转换：屏幕坐标 -> 画板坐标
   * 思路：
   * 1. 减去画布中心偏移
   * 2. 除以缩放比例
   * 3. 减去平移偏移
   */
  private toCanvasCoords(screenX: number, screenY: number): Coords {
    const centerX = this.canvasWidth / 2
    const centerY = this.canvasHeight / 2
    return {
      x: (screenX - centerX) / this.zoomScale - this.offsetX,
      y: (screenY - centerY) / this.zoomScale - this.offsetY
    }
  }

  // ========== 工具栏 ==========
  @Builder Toolbar() {
    Row() {
      // 返回按钮
      this.ToolButton('返回')

      Blank()

      // 工具组（预留位置，后续添加工具按钮）
      Text('工具')
        .fontSize(14)
        .fontColor('#5C5E5C')

      Blank()
    }
    .width('100%')
    .height(48)
    .padding({ left: 12, right: 12 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }

  /**
   * 工具按钮组件
   * 思路：统一的按钮样式，根据状态改变外观
   */
  @Builder ToolButton(label: string) {
    Text(label)
      .fontSize(14)
      .fontColor('#020204')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
  }

  // ========== 底部控制栏 ==========
  @Builder ControlPanel() {
    Row() {
      // 网格开关
      this.ControlItem('显示网格', this.showGrid, () => {
        this.showGrid = !this.showGrid
        this.render()
      })

      Blank()

      // 缩放信息
      Text(`缩放: ${this.zoomScale.toFixed(1)}x`)
        .fontSize(12)
        .fontColor('#5C5E5C')

      Blank()

      // 重置视图按钮
      this.ControlItem('重置视图', false, () => {
        this.resetView()
      })
    }
    .width('100%')
    .height(48)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .border({ width: { top: 1 }, color: '#F0F0F0' })
  }

  /**
   * 控制项组件
   * 思路：根据激活状态改变样式
   */
  @Builder ControlItem(label: string, isActive: boolean, onClick: () => void) {
    Row() {
      if (isActive) {
        // 激活状态的指示器
        Circle()
          .width(8)
          .height(8)
          .fill('#2825E8')
      }
      Text(label)
        .fontSize(14)
        .fontColor(isActive ? '#2825E8' : '#5C5E5C')
    }
    .onClick(onClick)
  }

  /**
   * 重置视图
   * 思路：将缩放和平移重置为初始值
   */
  private resetView(): void {
    this.zoomScale = 1.0
    this.offsetX = 0
    this.offsetY = 0
    this.render()
  }
}
