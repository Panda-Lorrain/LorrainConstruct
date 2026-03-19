// Re-export types from centralized location
export { GeometryShape, ShapeType, PointShape, SegmentShape, CircleShape, PolygonShape } from '../types/MathModel'

/**
 * GeoGebra 命令生成器
 * NOTE: This is for INITIAL model loading only - not for interactive editing
 * The geometry board is now view-only after initialization.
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
