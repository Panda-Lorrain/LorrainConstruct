import type { GeometryShape } from './geometry-shape'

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
