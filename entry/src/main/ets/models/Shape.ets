import { AppConstants } from '../constants'
import { Coords } from '../types'

/**
 * 图形类型
 */
export type ShapeType = 'select' | 'point' | 'line' | 'ray' | 'circle' | 'arc' | 'rectangle' | 'polygon' | 'text' | 'measure' | 'label'

/**
 * 图形基类接口
 */
export interface Shape {
  // ========== 基础属性 ==========
  id: string              // 唯一标识
  type: ShapeType        // 图形类型
  visible: boolean       // 是否可见
  locked: boolean        // 是否锁定
  selected: boolean       // 是否选中

  // ========== 显示属性 ==========
  color: string          // 颜色
  lineWidth: number      // 线宽
  opacity: number        // 透明度（0-1）
  zIndex: number         // 层级

  // ========== 位置信息 ==========
  position: Coords       // 基本位置（根据图形类型不同含义不同）
  rotation: number        // 旋转角度（弧度）
}

/**
 * 点图形
 */
export interface PointShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.POINT
  x: number              // X 坐标
  y: number              // Y 坐标
  radius: number         // 显示半径
  label?: string         // 标签（如 A、B、C）
  labelPosition: 'top' | 'bottom' | 'left' | 'right' // 标签位置
}

/**
 * 线段图形
 */
export interface LineShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.LINE
  x1: number            // 起点 X
  y1: number            // 起点 Y
  x2: number            // 终点 X
  y2: number            // 终点 Y
  label?: string         // 线段标签
  arrowStart?: boolean   // 是否显示起点箭头
  arrowEnd?: boolean     // 是否显示终点箭头
}

/**
 * 射线图形
 */
export interface RayShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.RAY
  x1: number            // 起点 X
  y1: number            // 起点 Y
  x2: number            // 方向点 X
  y2: number            // 方向点 Y
  label?: string         // 射线标签
}

/**
 * 圆图形
 */
export interface CircleShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.CIRCLE
  cx: number            // 圆心 X
  cy: number            // 圆心 Y
  radius: number        // 半径
  label?: string        // 圆标签
  showCenter?: boolean  // 是否显示圆心
  showRadius?: boolean  // 是否显示半径标注
}

/**
 * 弧图形
 */
export interface ArcShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.ARC
  cx: number            // 圆心 X
  cy: number            // 圆心 Y
  radius: number        // 半径
  startAngle: number    // 起始角度（弧度）
  endAngle: number      // 结束角度（弧度）
  label?: string        // 弧标签
}

/**
 * 矩形图形
 */
export interface RectangleShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.RECTANGLE
  x: number            // 左上角 X
  y: number            // 左上角 Y
  width: number        // 宽度
  height: number       // 高度
  label?: string       // 矩形标签
  cornerRadius?: number // 圆角半径
}

/**
 * 多边形图形
 */
export interface PolygonShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.POLYGON
  points: Coords[]     // 顶点数组
  closed: boolean      // 是否闭合
  label?: string       // 多边形标签
  labelIndex?: number  // 标签显示的顶点索引
}

/**
 * 文字图形
 */
export interface TextShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.TEXT
  content: string      // 文字内容
  x: number            // X 坐标
  y: number            // Y 坐标
  fontSize: number     // 字号
  fontFamily: string   // 字体
  textAlign: 'left' | 'center' | 'right' // 文字对齐方式
}

/**
 * 角度标记
 */
export interface AngleShape extends Shape {
  type: typeof AppConstants.TOOL_TYPE.ANGLE
  vertex: Coords       // 顶点
  side1: Coords        // 边1 方向点
  side2: Coords        // 边2 方向点
  radius?: number      // 标记半径
  label?: string       // 角度标签
}

/**
 * 图形工厂
 */
export class ShapeFactory {
  /**
   * 创建点图形
   */
  static createPoint(x: number, y: number, label?: string): PointShape {
    return {
      id: `shape_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      type: AppConstants.TOOL_TYPE.POINT,
      visible: true,
      locked: false,
      selected: false,
      color: AppConstants.ColorConstants.SHAPE_DEFAULT,
      lineWidth: AppConstants.LINE_WIDTH,
      opacity: 1,
      zIndex: 0,
      x,
      y,
      radius: AppConstants.POINT_RADIUS,
      label,
      labelPosition: 'top',
      position: { x, y },
      rotation: 0
    }
  }

  /**
   * 创建线段图形
   */
  static createLine(x1: number, y1: number, x2: number, y2: number): LineShape {
    const id = `shape_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
    const centerX = (x1 + x2) / 2
    const centerY = (y1 + y2) / 2

    return {
      id,
      type: AppConstants.TOOL_TYPE.LINE,
      visible: true,
      locked: false,
      selected: false,
      color: AppConstants.ColorConstants.SHAPE_DEFAULT,
      lineWidth: AppConstants.LINE_WIDTH,
      opacity: 1,
      zIndex: 0,
      x1,
      y1,
      x2,
      y2,
      position: { x: centerX, y: centerY },
      rotation: 0
    }
  }

  /**
   * 创建圆图形
   */
  static createCircle(cx: number, cy: number, radius: number = 50): CircleShape {
    const id = `shape_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`

    return {
      id,
      type: AppConstants.TOOL_TYPE.CIRCLE,
      visible: true,
      locked: false,
      selected: false,
      color: AppConstants.ColorConstants.SHAPE_DEFAULT,
      lineWidth: AppConstants.LINE_WIDTH,
      opacity: 1,
      zIndex: 0,
      cx,
      cy,
      radius,
      showCenter: false,
      showRadius: false,
      position: { x: cx, y: cy },
      rotation: 0
    }
  }

  /**
   * 创建矩形图形
   */
  static createRectangle(x: number, y: number, width: number = 100, height: number = 50): RectangleShape {
    const id = `shape_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`

    return {
      id,
      type: AppConstants.TOOL_TYPE.RECTANGLE,
      visible: true,
      locked: false,
      selected: false,
      color: AppConstants.ColorConstants.SHAPE_DEFAULT,
      lineWidth: AppConstants.LINE_WIDTH,
      opacity: 1,
      zIndex: 0,
      x,
      y,
      width,
      height,
      cornerRadius: 0,
      position: { x: x + width / 2, y: y + height / 2 },
      rotation: 0
    }
  }
}
