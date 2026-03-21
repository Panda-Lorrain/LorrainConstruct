import type { IAIProvider } from './ai-provider.interface'
import type { AnalyzeResult, ChatResult, RecognitionResult, MathModel, GeometryShape } from '../../models/index'

/**
 * Mock AI Provider
 * Returns predefined responses for testing and development
 */
export class MockAIProvider implements IAIProvider {
  getName(): string {
    return 'mock'
  }

  async analyzeImage(_imageBase64: string, mode: 'fast' | 'detailed'): Promise<AnalyzeResult> {
    // Simulate processing delay
    await this.delay(mode === 'fast' ? 500 : 1000)

    // Return mock triangle data
    return {
      text: '这是一道关于三角形的题目。已知点A(2,3)、点B(-1,1)、点C(3,-2)，求三角形ABC的面积。',
      model: this.createTriangleModel()
    }
  }

  async chat(message: string, _context?: { history?: Array<{ role: string; content: string }>; geometryState?: string }): Promise<ChatResult> {
    await this.delay(300)

    // Generate response based on keywords in message
    const lowerMessage = message.toLowerCase()

    if (lowerMessage.includes('三角形') || lowerMessage.includes('triangle')) {
      return {
        reply: '好的，我来帮你画一个三角形。已创建三个顶点 A(2,3)、B(-1,1)、C(3,-2) 并连接成三角形。',
        geometryCommands: [
          'A = (2, 3)',
          'B = (-1, 1)',
          'C = (3, -2)',
          'polygon(A, B, C)'
        ]
      }
    }

    if (lowerMessage.includes('圆') || lowerMessage.includes('circle')) {
      return {
        reply: '好的，我来画一个圆。圆心在原点，半径为5。',
        geometryCommands: [
          'O = (0, 0)',
          'c = Circle(O, 5)'
        ]
      }
    }

    if (lowerMessage.includes('点') || lowerMessage.includes('point')) {
      return {
        reply: '我来创建一个点。',
        geometryCommands: [
          'P = (0, 0)'
        ]
      }
    }

    if (lowerMessage.includes('线') || lowerMessage.includes('line') || lowerMessage.includes('segment')) {
      return {
        reply: '好的，我来画一条线段。',
        geometryCommands: [
          'A = (0, 0)',
          'B = (5, 5)',
          'Segment(A, B)'
        ]
      }
    }

    if (lowerMessage.includes('多边形') || lowerMessage.includes('polygon')) {
      return {
        reply: '好的，我来画一个多边形。',
        geometryCommands: [
          'A = (0, 0)',
          'B = (4, 0)',
          'C = (5, 3)',
          'D = (2, 5)',
          'polygon(A, B, C, D)'
        ]
      }
    }

    // Default response
    return {
      reply: '我可以帮助你创建几何图形。请告诉我你想画什么，例如：三角形、圆、点、线段或多边形。',
      geometryCommands: []
    }
  }

  async recognizeImage(_imageBase64: string): Promise<RecognitionResult> {
    await this.delay(800)

    return {
      text: '识别到几何图形：三角形 ABC',
      commands: [
        'A = (2, 3)',
        'B = (-1, 1)',
        'C = (3, -2)',
        'polygon(A, B, C)'
      ],
      confidence: 0.95
    }
  }

  private createTriangleModel(): MathModel {
    const shapes: GeometryShape[] = [
      { name: 'A', type: 'point', x: 2, y: 3, color: '#FF0000', visible: true },
      { name: 'B', type: 'point', x: -1, y: 1, color: '#00FF00', visible: true },
      { name: 'C', type: 'point', x: 3, y: -2, color: '#0000FF', visible: true },
      { name: 'a', type: 'segment', x1: -1, y1: 1, x2: 3, y2: -2, color: '#000000', visible: true },
      { name: 'b', type: 'segment', x1: 2, y1: 3, x2: 3, y2: -2, color: '#000000', visible: true },
      { name: 'c', type: 'segment', x1: 2, y1: 3, x2: -1, y2: 1, color: '#000000', visible: true }
    ]

    return {
      version: '1.0',
      shapes,
      metadata: {
        title: '三角形题目',
        description: '已知三点求三角形面积',
        createdAt: new Date().toISOString()
      }
    }
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms))
  }
}
