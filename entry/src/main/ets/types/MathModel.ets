import { Coords } from './Coords'

/**
 * Shape type enumeration
 */
export type ShapeType = 'point' | 'line' | 'segment' | 'circle' | 'polygon' | 'arc' | 'angle' | 'conic' | 'text'

/**
 * Base geometry shape interface
 * Combines requirements from both BridgeService and model usage
 */
export interface GeometryShape {
  /** Shape name (e.g., A, B, C) */
  name: string
  /** Shape type */
  type: ShapeType
  /** Visibility flag */
  visible?: boolean
  /** Selection state */
  selected?: boolean
  /** Color (hex string) */
  color?: string
  /** GeoGebra raw data */
  ggbData?: Record<string, string | number>

  // Point properties
  x?: number
  y?: number
  label?: string

  // Line properties
  x1?: number
  y1?: number
  x2?: number
  y2?: number

  // Circle properties
  radius?: number

  // Polygon properties
  points?: Coords[]

  // Segment properties
  startPoint?: string
  endPoint?: string
  center?: string

  // Vertices for polygon
  vertices?: string[]

  // Text/Conic properties
  equation?: string
  text?: string
  fontSize?: number
}

/**
 * Point shape with required coordinates
 */
export interface PointShape extends GeometryShape {
  type: 'point'
  x: number
  y: number
  label?: string
}

/**
 * Line shape with two points
 */
export interface LineShape extends GeometryShape {
  type: 'line'
  x1: number
  y1: number
  x2: number
  y2: number
}

/**
 * Segment shape with two endpoints
 */
export interface SegmentShape extends GeometryShape {
  type: 'segment'
  x1: number
  y1: number
  x2: number
  y2: number
}

/**
 * Circle shape with center and radius
 */
export interface CircleShape extends GeometryShape {
  type: 'circle'
  x: number
  y: number
  radius: number
}

/**
 * Polygon shape with multiple points
 */
export interface PolygonShape extends GeometryShape {
  type: 'polygon'
  points: Coords[]
}

/**
 * Model metadata interface
 */
export interface ModelMetadata {
  title?: string
  description?: string
  createdAt?: string
  updatedAt?: string
}

/**
 * Math model data structure
 */
export interface MathModel {
  version: string
  shapes: GeometryShape[]
  metadata?: ModelMetadata
}