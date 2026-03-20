import type { GeometryShape, MathModel } from '../../models/index'
import { logger } from '../../utils/index'

/**
 * Geometry Builder Service
 * Converts geometry descriptions to GeoGebra commands
 */
export class GeometryBuilderService {
  /**
   * Convert MathModel to GeoGebra commands
   */
  modelToCommands(model: MathModel): string[] {
    const commands: string[] = []

    for (const shape of model.shapes) {
      const cmd = this.shapeToCommand(shape)
      if (cmd) {
        commands.push(cmd)
      }
    }

    return commands
  }

  /**
   * Convert single shape to GeoGebra command
   */
  shapeToCommand(shape: GeometryShape): string | null {
    switch (shape.type) {
      case 'point':
        return this.pointToCommand(shape)

      case 'line':
        return this.lineToCommand(shape)

      case 'segment':
        return this.segmentToCommand(shape)

      case 'circle':
        return this.circleToCommand(shape)

      case 'polygon':
        return this.polygonToCommand(shape)

      case 'text':
        return this.textToCommand(shape)

      default:
        logger.warn(`Unknown shape type: ${shape.type}`)
        return null
    }
  }

  private pointToCommand(shape: GeometryShape): string {
    if (shape.x !== undefined && shape.y !== undefined) {
      return `${shape.name} = (${shape.x}, ${shape.y})`
    }
    return `${shape.name} = (0, 0)`
  }

  private lineToCommand(shape: GeometryShape): string {
    if (shape.x1 !== undefined && shape.y1 !== undefined && shape.x2 !== undefined && shape.y2 !== undefined) {
      return `${shape.name}: Line((${shape.x1}, ${shape.y1}), (${shape.x2}, ${shape.y2}))`
    }
    return `${shape.name}: Line((0, 0), (1, 1))`
  }

  private segmentToCommand(shape: GeometryShape): string {
    // If we have coordinate pairs
    if (shape.x1 !== undefined && shape.y1 !== undefined && shape.x2 !== undefined && shape.y2 !== undefined) {
      return `Segment((${shape.x1}, ${shape.y1}), (${shape.x2}, ${shape.y2}))`
    }
    // If we have point references
    if (shape.startPoint && shape.endPoint) {
      return `Segment(${shape.startPoint}, ${shape.endPoint})`
    }
    return 'Segment((0, 0), (1, 1))'
  }

  private circleToCommand(shape: GeometryShape): string {
    // Circle with center coordinates and radius
    if (shape.x !== undefined && shape.y !== undefined && shape.radius !== undefined) {
      return `${shape.name}: Circle((${shape.x}, ${shape.y}), ${shape.radius})`
    }
    // Circle with center point reference and radius
    if (shape.center && shape.radius !== undefined) {
      return `${shape.name}: Circle(${shape.center}, ${shape.radius})`
    }
    return `${shape.name}: Circle((0, 0), 5)`
  }

  private polygonToCommand(shape: GeometryShape): string {
    // Polygon with coordinate array
    if (shape.points && shape.points.length >= 3) {
      const pointsStr = shape.points.map(p => `(${p.x}, ${p.y})`).join(', ')
      return `polygon(${pointsStr})`
    }
    // Polygon with vertex references
    if (shape.vertices && shape.vertices.length >= 3) {
      return `polygon(${shape.vertices.join(', ')})`
    }
    return 'polygon((0, 0), (1, 0), (0.5, 1))'
  }

  private textToCommand(shape: GeometryShape): string | null {
    if (shape.x !== undefined && shape.y !== undefined && shape.text) {
      return `Text("${shape.text}", (${shape.x}, ${shape.y}))`
    }
    return null
  }

  /**
   * Generate commands from natural language description
   */
  generateFromDescription(description: string): string[] {
    const commands: string[] = []
    const lower = description.toLowerCase()

    if (lower.includes('三角形') || lower.includes('triangle')) {
      commands.push(
        'A = (0, 0)',
        'B = (4, 0)',
        'C = (2, 3)',
        'polygon(A, B, C)'
      )
    }

    if (lower.includes('圆') || lower.includes('circle')) {
      commands.push(
        'O = (0, 0)',
        'c: Circle(O, 5)'
      )
    }

    if (lower.includes('正方形') || lower.includes('square')) {
      commands.push(
        'A = (0, 0)',
        'B = (4, 0)',
        'C = (4, 4)',
        'D = (0, 4)',
        'polygon(A, B, C, D)'
      )
    }

    if (lower.includes('矩形') || lower.includes('rectangle') || lower.includes('长方形')) {
      commands.push(
        'A = (0, 0)',
        'B = (6, 0)',
        'C = (6, 4)',
        'D = (0, 4)',
        'polygon(A, B, C, D)'
      )
    }

    return commands
  }
}

export const geometryBuilderService = new GeometryBuilderService()
