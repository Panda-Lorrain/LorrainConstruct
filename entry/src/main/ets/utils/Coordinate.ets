import { Coords } from '../types'

/**
 * 坐标转换工具类
 */
export class Coordinate {
  /**
   * 坐标转换：画板坐标 -> 屏幕坐标
   *
   * @param canvasX - 画板 X 坐标
   * @param canvasY - 画板 Y 坐标
   * @param offsetX - X 轴平移偏移
   * @param offsetY - Y 轴平移偏移
   * @param zoomScale - 缩放比例
   * @param canvasWidth - 画板宽度
   * @param canvasHeight - 画板高度
   * @returns 屏幕坐标
   */
  static toScreenCoords(
    canvasX: number,
    canvasY: number,
    offsetX: number,
    offsetY: number,
    zoomScale: number,
    canvasWidth: number,
    canvasHeight: number
  ): Coords {
    const centerX = canvasWidth / 2
    const centerY = canvasHeight / 2
    return {
      x: (canvasX + offsetX) * zoomScale + centerX,
      y: (canvasY + offsetY) * zoomScale + centerY
    }
  }

  /**
   * 坐标转换：屏幕坐标 -> 画板坐标
   *
   * @param screenX - 屏幕 X 坐标
   * @param screenY - 屏幕 Y 坐标
   * @param offsetX - X 轴平移偏移
   * @param offsetY - Y 轴平移偏移
   * @param zoomScale - 缩放比例
   * @param canvasWidth - 画板宽度
   * @param canvasHeight - 画板高度
   * @returns 画板坐标
   */
  static toCanvasCoords(
    screenX: number,
    screenY: number,
    offsetX: number,
    offsetY: number,
    zoomScale: number,
    canvasWidth: number,
    canvasHeight: number
  ): Coords {
    const centerX = canvasWidth / 2
    const centerY = canvasHeight / 2
    return {
      x: (screenX - centerX) / zoomScale - offsetX,
      y: (screenY - centerY) / zoomScale - offsetY
    }
  }
}
