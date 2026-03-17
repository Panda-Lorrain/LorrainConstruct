import { Coords } from '../types'
import { AppConstants } from '../constants'

/**
 * 矩形类型
 */
export interface Rect {
  x: number
  y: number
  width: number
  height: number
}

/**
 * 线段类型
 */
export interface LineSegment {
  x1: number
  y1: number
  x2: number
  y2: number
}

/**
 * 几何计算工具类
 */
export class Geometry {
  /**
   * 计算两点之间的距离
   *
   * @param p1 - 点1
   * @param p2 - 点2
   * @returns 距离
   */
  static distance(p1: Coords, p2: Coords): number {
    const dx = p2.x - p1.x
    const dy = p2.y - p1.y
    return Math.sqrt(dx * dx + dy * dy)
  }

  /**
   * 计算点到线段的距离
   *
   * @param point - 点
   * @param lineStart - 线段起点
   * @param lineEnd - 线段终点
   * @returns 距离
   */
  static pointToLineDistance(point: Coords, lineStart: Coords, lineEnd: Coords): number {
    const A = point.x - lineStart.x
    const B = point.y - lineStart.y
    const C = lineEnd.x - lineStart.x
    const D = lineEnd.y - lineStart.y

    const dot = A * C + B * D
    const lenSq = C * C + D * D

    let param = -1

    if (lenSq !== 0) {
      param = dot / lenSq
    }

    let xx: number, yy: number

    if (param < 0) {
      xx = lineStart.x
      yy = lineStart.y
    } else if (param > 1) {
      xx = lineEnd.x
      yy = lineEnd.y
    } else {
      xx = lineStart.x + param * C
      yy = lineStart.y + param * D
    }

    const dx = point.x - xx
    const dy = point.y - yy

    return Math.sqrt(dx * dx + dy * dy)
  }

  /**
   * 计算三点构成的角度
   *
   * @param vertex - 顶点
   * @param p1 - 点1
   * @param p2 - 点2
   * @returns 角度（弧度）
   */
  static angle(vertex: Coords, p1: Coords, p2: Coords): number {
    const angle1 = Math.atan2(p1.y - vertex.y, p1.x - vertex.x)
    const angle2 = Math.atan2(p2.y - vertex.y, p2.x - vertex.x)
    let angle = angle2 - angle1

    if (angle < 0) {
      angle += 2 * Math.PI
    }

    return angle
  }

  /**
   * 判断点是否在圆内
   *
   * @param point - 点
   * @param center - 圆心
   * @param radius - 半径
   * @returns 是否在圆内
   */
  static isPointInCircle(point: Coords, center: Coords, radius: number): boolean {
    const dist = Geometry.distance(point, center)
    return dist <= radius
  }

  /**
   * 判断点是否在矩形内
   *
   * @param point - 点
   * @param rect - 矩形（x, y 为左上角）
   * @returns 是否在矩形内
   */
  static isPointInRect(point: Coords, rect: Rect): boolean {
    return point.x >= rect.x &&
           point.x <= rect.x + rect.width &&
           point.y >= rect.y &&
           point.y <= rect.y + rect.height
  }

  /**
   * 计算两条直线的交点
   *
   * @param line1 - 直线1
   * @param line2 - 直线2
   * @returns 交点，如果平行则返回 null
   */
  static lineIntersection(line1: LineSegment,
                      line2: LineSegment): Coords | null {
    const x1 = line1.x1, y1 = line1.y1
    const x2 = line1.x2, y2 = line1.y2
    const x3 = line2.x1, y3 = line2.y1
    const x4 = line2.x2, y4 = line2.y2

    const denom = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4)

    if (denom === 0) {
      return null // 平行线
    }

    const t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / denom
    const u = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / denom

    return {
      x: x1 + t * (x2 - x1),
      y: y1 + t * (y2 - y1)
    }
  }

  /**
   * 计算点到直线的距离
   *
   * @param point - 点
   * @param line - 直线（两点定义）
   * @returns 距离
   */
  static pointToLine(point: Coords, line: LineSegment): number {
    const A = point.x - line.x1
    const B = point.y - line.y1
    const C = line.x2 - line.x1
    const D = line.y2 - line.y1

    const dot = A * C + B * D
    const lenSq = C * C + D * D

    if (lenSq === 0) {
      return Geometry.distance(point, { x: line.x1, y: line.y1 })
    }

    const param = dot / lenSq

    const xx = line.x1 + param * C
    const yy = line.y1 + param * D

    const dx = point.x - xx
    const dy = point.y - yy

    return Math.sqrt(dx * dx + dy * dy)
  }

  /**
   * 弧度转角度
   */
  static radToDeg(rad: number): number {
    return rad * 180 / Math.PI
  }

  /**
   * 角度转弧度
   */
  static degToRad(deg: number): number {
    return deg * Math.PI / 180
  }

  /**
   * 计算多边形面积
   *
   * @param points - 多边形顶点
   * @returns 面积
   */
  static polygonArea(points: Coords[]): number {
    let area = 0
    const n = points.length

    for (let i = 0; i < n; i++) {
      const j = (i + 1) % n
      area += points[i].x * points[j].y
      area -= points[j].x * points[i].y
    }

    return Math.abs(area / 2)
  }

  /**
   * 判断点是否在多边形内
   *
   * @param point - 点
   * @param polygon - 多边形顶点
   * @returns 是否在多边形内
   */
  static isPointInPolygon(point: Coords, polygon: Coords[]): boolean {
    let inside = false
    const n = polygon.length

    for (let i = 0, j = n - 1; i < n; j = i++) {
      const xi = polygon[i].x, yi = polygon[i].y
      const xj = polygon[j].x, yj = polygon[j].y

      if (((yi > point.y) !== (yj > point.y)) &&
          (point.x < (xj - xi) * (point.y - yi) / (yj - yi) + xi)) {
        inside = !inside
      }
    }

    return inside
  }
}
