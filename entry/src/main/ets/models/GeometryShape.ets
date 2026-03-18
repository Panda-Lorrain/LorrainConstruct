import { Coords } from '../types'

/**
 * 几何图形类型
 */
export type ShapeType = 'point' | 'line' | 'segment' | 'circle' | 'polygon' | 'arc' | 'angle'

/**
 * 几何图形基础接口
 */
export interface GeometryShape {
  /** 图形名称（如 A, B, C） */
  name: string

  /** 图形类型 */
  type: ShapeType

  /** 是否可见 */
  visible: boolean

  /** 是否选中 */
  selected: boolean

  /** GeoGebra 原始数据 */
  ggbData?: Record<string, string | number>
}

/**
 * 点
 */
export interface PointShape extends GeometryShape {
  type: 'point'
  x: number
  y: number
  label?: string
}

/**
 * 线段
 */
export interface SegmentShape extends GeometryShape {
  type: 'segment'
  startPoint: string  // 起点名称
  endPoint: string    // 终点名称
}

/**
 * 圆
 */
export interface CircleShape extends GeometryShape {
  type: 'circle'
  center: string      // 圆心名称
  radius: number
}

/**
 * 多边形
 */
export interface PolygonShape extends GeometryShape {
  type: 'polygon'
  vertices: string[]  // 顶点名称数组
}

/**
 * GeoGebra 命令生成器
 */
export class GGBCommandBuilder {
  private commands: string[] = []

  /**
   * 添加点
   */
  addPoint(name: string, x: number, y: number): GGBCommandBuilder {
    this.commands.push(`${name} = (${x}, ${y})`)
    return this
  }

  /**
   * 添加线段
   */
  addSegment(name: string, p1: string, p2: string): GGBCommandBuilder {
    this.commands.push(`${name} = Segment(${p1}, ${p2})`)
    return this
  }

  /**
   * 添加直线
   */
  addLine(name: string, p1: string, p2: string): GGBCommandBuilder {
    this.commands.push(`${name} = Line(${p1}, ${p2})`)
    return this
  }

  /**
   * 添加圆（圆心+半径）
   */
  addCircle(name: string, center: string, radius: number): GGBCommandBuilder {
    this.commands.push(`${name} = Circle(${center}, ${radius})`)
    return this
  }

  /**
   * 添加圆（圆心+过点）
   */
  addCircleThroughPoint(name: string, center: string, point: string): GGBCommandBuilder {
    this.commands.push(`${name} = Circle(${center}, ${point})`)
    return this
  }

  /**
   * 添加多边形
   */
  addPolygon(name: string, ...points: string[]): GGBCommandBuilder {
    this.commands.push(`${name} = Polygon(${points.join(', ')})`)
    return this
  }

  /**
   * 添加交点
   */
  addIntersection(name: string, obj1: string, obj2: string): GGBCommandBuilder {
    this.commands.push(`${name} = Intersect(${obj1}, ${obj2})`)
    return this
  }

  /**
   * 添加中点
   */
  addMidpoint(name: string, p1: string, p2: string): GGBCommandBuilder {
    this.commands.push(`${name} = Midpoint(${p1}, ${p2})`)
    return this
  }

  /**
   * 添加垂线
   */
  addPerpendicular(name: string, point: string, line: string): GGBCommandBuilder {
    this.commands.push(`${name} = PerpendicularLine(${point}, ${line})`)
    return this
  }

  /**
   * 添加平行线
   */
  addParallel(name: string, point: string, line: string): GGBCommandBuilder {
    this.commands.push(`${name} = Parallel(${point}, ${line})`)
    return this
  }

  /**
   * 设置颜色
   */
  setColor(name: string, r: number, g: number, b: number): GGBCommandBuilder {
    this.commands.push(`SetColor(${name}, ${r}, ${g}, ${b})`)
    return this
  }

  /**
   * 显示标签
   */
  showLabel(name: string, show: boolean = true): GGBCommandBuilder {
    this.commands.push(`ShowLabel(${name}, ${show})`)
    return this
  }

  /**
   * 获取所有命令
   */
  build(): string[] {
    return [...this.commands]
  }

  /**
   * 清空命令
   */
  reset(): void {
    this.commands = []
  }
}
