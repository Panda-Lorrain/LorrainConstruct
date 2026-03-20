import type { MathModel, GeometryShape, Coords } from '../../models/index'
import { logger } from '../../utils/index'

/**
 * Math Parser Service
 * Parses AI-generated text into MathModel
 */
export class MathParserService {
  /**
   * Parse AI response text into MathModel
   */
  parseToModel(text: string): MathModel {
    const shapes: GeometryShape[] = []

    // Parse points: P(1, 2) or P = (1, 2)
    const pointRegex = /([A-Z])\s*(?:=\s*)?\(([-\d.]+)\s*,\s*([-\d.]+)\)/g
    let match
    while ((match = pointRegex.exec(text)) !== null) {
      shapes.push({
        name: match[1],
        type: 'point',
        x: parseFloat(match[2]),
        y: parseFloat(match[3]),
        visible: true
      })
    }

    // Parse circles: Circle(O, r) or c: Circle(O, r)
    const circleRegex = /(?:([a-z]):\s*)?Circle\s*\(\s*([A-Z])\s*,\s*([-\d.]+)\s*\)/gi
    while ((match = circleRegex.exec(text)) !== null) {
      const circleName = match[1] || 'c'
      shapes.push({
        name: circleName,
        type: 'circle',
        center: match[2],
        radius: parseFloat(match[3]),
        visible: true
      })
    }

    // Parse segments: Segment(A, B)
    const segmentRegex = /Segment\s*\(\s*([A-Z])\s*,\s*([A-Z])\s*\)/gi
    while ((match = segmentRegex.exec(text)) !== null) {
      shapes.push({
        name: `${match[1]}${match[2]}`,
        type: 'segment',
        startPoint: match[1],
        endPoint: match[2],
        visible: true
      })
    }

    // Parse polygons: polygon(A, B, C, ...)
    const polygonRegex = /polygon\s*\(([^)]+)\)/gi
    while ((match = polygonRegex.exec(text)) !== null) {
      const vertices = match[1].split(',').map(v => v.trim())
      shapes.push({
        name: `poly_${shapes.length}`,
        type: 'polygon',
        vertices,
        visible: true
      })
    }

    logger.debug('Parsed shapes from text', { count: shapes.length })

    return {
      version: '1.0',
      shapes,
      metadata: {
        description: text.slice(0, 200),
        createdAt: new Date().toISOString()
      }
    }
  }

  /**
   * Extract coordinates from text
   */
  extractCoordinates(text: string): Coords[] {
    const coords: Coords[] = []
    const coordRegex = /\(([-\d.]+)\s*,\s*([-\d.]+)\)/g

    let match
    while ((match = coordRegex.exec(text)) !== null) {
      coords.push({
        x: parseFloat(match[1]),
        y: parseFloat(match[2])
      })
    }

    return coords
  }

  /**
   * Validate MathModel structure
   */
  validateModel(model: MathModel): boolean {
    if (!model.version || !model.shapes) {
      return false
    }

    for (const shape of model.shapes) {
      if (!shape.name || !shape.type) {
        return false
      }
    }

    return true
  }
}

export const mathParserService = new MathParserService()
