import { ColorConstants, AppConstants } from '../constants'

/**
 * Canvas 辅助工具类
 */
export class CanvasHelper {
  /**
   * 绘制网格
   *
   * @param ctx - Canvas 渲染上下文
   * @param canvasWidth - 画板宽度
   * @param canvasHeight - 画板高度
   * @param gridSize - 网格间距
   * @param zoomScale - 缩放比例
   * @param offsetX - X 轴平移偏移
   * @param offsetY - Y 轴平移偏移
   */
  static drawGrid(
    ctx: CanvasRenderingContext2D,
    canvasWidth: number,
    canvasHeight: number,
    gridSize: number,
    zoomScale: number,
    offsetX: number,
    offsetY: number
  ): void {
    const step = gridSize * zoomScale

    // 计算网格起始偏移（实现网格随画板平移）
    const startX = (canvasWidth / 2 + offsetX * zoomScale) % step
    const startY = (canvasHeight / 2 + offsetY * zoomScale) % step

    ctx.strokeStyle = ColorConstants.GRID
    ctx.lineWidth = AppConstants.GRID_LINE_WIDTH

    // 绘制纵向网格线
    ctx.beginPath()
    for (let x = startX; x < canvasWidth; x += step) {
      ctx.moveTo(x, 0)
      ctx.lineTo(x, canvasHeight)
    }
    ctx.stroke()

    // 绘制横向网格线
    ctx.beginPath()
    for (let y = startY; y < canvasHeight; y += step) {
      ctx.moveTo(0, y)
      ctx.lineTo(canvasWidth, y)
    }
    ctx.stroke()
  }

  /**
   * 绘制坐标轴
   *
   * @param ctx - Canvas 渲染上下文
   * @param canvasWidth - 画板宽度
   * @param canvasHeight - 画板高度
   */
  static drawCoordinateAxes(
    ctx: CanvasRenderingContext2D,
    canvasWidth: number,
    canvasHeight: number
  ): void {
    const centerX = canvasWidth / 2
    const centerY = canvasHeight / 2

    ctx.strokeStyle = ColorConstants.AXIS
    ctx.lineWidth = AppConstants.AXIS_LINE_WIDTH

    // 绘制 X 轴
    ctx.beginPath()
    ctx.moveTo(0, centerY)
    ctx.lineTo(canvasWidth, centerY)
    ctx.stroke()

    // 绘制 Y 轴
    ctx.beginPath()
    ctx.moveTo(centerX, 0)
    ctx.lineTo(centerX, canvasHeight)
    ctx.stroke()

    // 绘制原点
    ctx.fillStyle = ColorConstants.AXIS
    ctx.beginPath()
    ctx.arc(centerX, centerY, 4, 0, 2 * Math.PI)
    ctx.fill()
  }

  /**
   * 清空并填充背景
   *
   * @param ctx - Canvas 渲染上下文
   * @param canvasWidth - 画板宽度
   * @param canvasHeight - 画板高度
   * @param bgColor - 背景色，默认白色
   */
  static clearAndFillBackground(
    ctx: CanvasRenderingContext2D,
    canvasWidth: number,
    canvasHeight: number,
    bgColor: string = ColorConstants.BG_PRIMARY
  ): void {
    ctx.clearRect(0, 0, canvasWidth, canvasHeight)
    ctx.fillStyle = bgColor
    ctx.fillRect(0, 0, canvasWidth, canvasHeight)
  }
}
