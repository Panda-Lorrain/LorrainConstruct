/**
 * HarmonyOS 交互数学播放器演示
 *
 * 这个组件展示了如何加载AI生成的数学模型并实现实时交互
 */

@Component
struct InteractiveMathPlayer {
  // 模型数据
  private model: InteractiveModel = null
  private controller: CanvasRenderingContext2D = null

  // 画布配置
  private readonly CANVAS_WIDTH = 800
  private readonly CANVAS_HEIGHT = 600
  private readonly SCALE = 50
  private readonly ORIGIN_X = this.CANVAS_WIDTH / 2
  private readonly ORIGIN_Y = this.CANVAS_HEIGHT / 2

  // 交互状态
  @State private draggingPoint: string = null
  @State private showConstraints: boolean = true
  @State private selectedPoint: string = null

  // 坐标转换方法
  private toScreenCoords(x: number, y: number): { x: number, y: number } {
    return {
      x: this.ORIGIN_X + x * this.SCALE,
      y: this.ORIGIN_Y - y * this.SCALE
    }
  }

  private toMathCoords(screenX: number, screenY: number): { x: number, y: number } {
    return {
      x: (screenX - this.ORIGIN_X) / this.SCALE,
      y: (this.ORIGIN_Y - screenY) / this.SCALE
    }
  }

  aboutToAppear() {
    // 加载模型数据
    this.loadModel()
  }

  build() {
    Column() {
      // 控制栏
      Row() {
        Button('重置')
          .onClick(() => this.resetModel())

        Toggle({ type: ToggleType.Check, name: '显示约束' })
          .selected(this.showConstraints)
          .onChange(isSelected => {
            this.showConstraints = isSelected
          })

        Button('导出图片')
          .onClick(() => this.exportImage())
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .padding(10)

      // 画布
      Canvas(this.controller)
        .width(this.CANVAS_WIDTH)
        .height(this.CANVAS_HEIGHT)
        .backgroundColor('#1a1a2e')
        .onTouch((event: TouchEvent) => {
          this.handleTouch(event)
        })
    }
  }

  private handleTouch(event: TouchEvent) {
    const touch = event.touches[0]
    const mathCoords = this.toMathCoords(touch.x, touch.y)

    switch (event.type) {
      case TouchType.Down:
        // 检查是否点击了点
        const point = this.findNearestPoint(mathCoords.x, mathCoords.y)
        if (point && this.model.points[point].draggable) {
          this.draggingPoint = point
          this.selectedPoint = point
        }
        break

      case TouchType.Move:
        // 拖拽点
        if (this.draggingPoint) {
          this.updateDraggingPoint(mathCoords.x, mathCoords.y)
        }
        break

      case TouchType.Up:
        this.draggingPoint = null
        break
    }
  }

  private findNearestPoint(x: number, y: number): string | null {
    let nearestPoint = null
    let minDistance = 0.2 // 最小距离阈值（数学单位）

    for (const [id, point] of Object.entries(this.model.points)) {
      const distance = Math.sqrt((point.x - x) ** 2 + (point.y - y) ** 2)
      if (distance < minDistance) {
        minDistance = distance
        nearestPoint = id
      }
    }

    return nearestPoint
  }

  private updateDraggingPoint(x: number, y: number) {
    if (!this.draggingPoint) return

    const point = this.model.points[this.draggingPoint]
    const oldX = point.x
    const oldY = point.y

    // 更新位置
    point.x = x
    point.y = y

    // 应用约束
    this.applyConstraints()

    // 重绘
    this.redraw()
  }

  private applyConstraints() {
    // 简化的约束求解
    for (const constraint of this.model.constraints) {
      switch (constraint.type) {
        case 'length_equal':
          this.applyLengthEqual(constraint)
          break
        case 'perpendicular':
          this.applyPerpendicular(constraint)
          break
      }
    }
  }

  private applyLengthEqual(constraint: Constraint) {
    if (constraint.elements.length < 2) return

    // 获取第一条线的长度作为参考
    const line1 = this.findLine(constraint.elements[0])
    if (!line1) return

    const length1 = this.calculateLineLength(line1)

    // 调整其他线的长度
    for (let i = 1; i < constraint.elements.length; i++) {
      const line2 = this.findLine(constraint.elements[i])
      if (!line2) continue

      const length2 = this.calculateLineLength(line2)
      const ratio = length1 / length2

      if (Math.abs(ratio - 1) > 0.01) {
        this.scaleLine(line2, ratio)
      }
    }
  }

  private applyPerpendicular(constraint: Constraint) {
    if (constraint.elements.length < 2) return

    const line1 = this.findLine(constraint.elements[0])
    const line2 = this.findLine(constraint.elements[1])

    if (!line1 || !line2) return

    // 计算点积
    const dot = this.calculateDotProduct(line1, line2)

    // 如果不垂直，调整
    if (Math.abs(dot) > 0.1) {
      this.makePerpendicular(line2, line1)
    }
  }

  // 渲染方法
  private redraw() {
    if (!this.controller) return

    const ctx = this.controller

    // 清空画布
    ctx.clearRect(0, 0, this.CANVAS_WIDTH, this.CANVAS_HEIGHT)

    // 绘制网格
    this.drawGrid(ctx)

    // 绘制线
    for (const line of this.model.lines) {
      this.drawLine(ctx, line)
    }

    // 绘制点
    for (const [id, point] of Object.entries(this.model.points)) {
      this.drawPoint(ctx, id, point)
    }

    // 绘制约束信息
    if (this.showConstraints) {
      this.drawConstraintInfo(ctx)
    }
  }

  private drawGrid(ctx: CanvasRenderingContext2D) {
    ctx.strokeStyle = '#2a2a4e'
    ctx.lineWidth = 1

    // 垂直线
    for (let x = 0; x <= this.CANVAS_WIDTH; x += this.SCALE) {
      ctx.beginPath()
      ctx.moveTo(x, 0)
      ctx.lineTo(x, this.CANVAS_HEIGHT)
      ctx.stroke()
    }

    // 水平线
    for (let y = 0; y <= this.CANVAS_HEIGHT; y += this.SCALE) {
      ctx.beginPath()
      ctx.moveTo(0, y)
      ctx.lineTo(this.CANVAS_WIDTH, y)
      ctx.stroke()
    }

    // 坐标轴
    ctx.strokeStyle = '#666666'
    ctx.lineWidth = 2

    // X轴
    ctx.beginPath()
    ctx.moveTo(0, this.ORIGIN_Y)
    ctx.lineTo(this.CANVAS_WIDTH, this.ORIGIN_Y)
    ctx.stroke()

    // Y轴
    ctx.beginPath()
    ctx.moveTo(this.ORIGIN_X, 0)
    ctx.lineTo(this.ORIGIN_X, this.CANVAS_HEIGHT)
    ctx.stroke()
  }

  private drawLine(ctx: CanvasRenderingContext2D, line: Line) {
    const start = this.model.points[line.start]
    const end = this.model.points[line.end]

    if (!start || !end) return

    const startPos = this.toScreenCoords(start.x, start.y)
    const endPos = this.toScreenCoords(end.x, end.y)

    ctx.strokeStyle = line.color
    ctx.lineWidth = line.width

    ctx.beginPath()
    ctx.moveTo(startPos.x, startPos.y)
    ctx.lineTo(endPos.x, endPos.y)
    ctx.stroke()

    // 绘制长度标注
    if (this.showConstraints) {
      const midX = (startPos.x + endPos.x) / 2
      const midY = (startPos.y + endPos.y) / 2
      const length = this.calculateLineLength(line)

      ctx.fillStyle = '#ffffff'
      ctx.font = '12px Arial'
      ctx.fillText(length.toFixed(2), midX + 5, midY - 5)
    }
  }

  private drawPoint(ctx: CanvasRenderingContext2D, id: string, point: Point) {
    const pos = this.toScreenCoords(point.x, point.y)

    // 绘制点
    ctx.fillStyle = this.selectedPoint === id ? '#ff006e' : point.color
    ctx.beginPath()
    ctx.arc(pos.x, pos.y, 6, 0, Math.PI * 2)
    ctx.fill()

    // 绘制标签
    ctx.fillStyle = '#ffffff'
    ctx.font = '14px Arial'
    ctx.fillText(point.label, pos.x + 10, pos.y - 10)

    // 如果可拖拽，绘制拖拽手柄
    if (point.draggable) {
      ctx.strokeStyle = '#4ecca3'
      ctx.lineWidth = 2
      ctx.beginPath()
      ctx.arc(pos.x, pos.y, 10, 0, Math.PI * 2)
      ctx.stroke()
    }
  }

  private drawConstraintInfo(ctx: CanvasRenderingContext2D) {
    let y = 30

    ctx.fillStyle = '#ffffff'
    ctx.font = '16px Arial'

    for (const constraint of this.model.constraints) {
      ctx.fillText(constraint.message, 20, y)
      y += 25
    }
  }

  // 工具方法
  private findLine(lineId: string): Line | null {
    for (const line of this.model.lines) {
      if (line.id === lineId) {
        return line
      }
    }
    return null
  }

  private calculateLineLength(line: Line): number {
    const start = this.model.points[line.start]
    const end = this.model.points[line.end]
    return Math.sqrt((start.x - end.x) ** 2 + (start.y - end.y) ** 2)
  }

  private calculateDotProduct(line1: Line, line2: Line): number {
    const p1 = this.model.points[line1.start]
    const p2 = this.model.points[line1.end]
    const p3 = this.model.points[line2.start]
    const p4 = this.model.points[line2.end]

    const dx1 = p2.x - p1.x
    const dy1 = p2.y - p1.y
    const dx2 = p4.x - p3.x
    const dy2 = p4.y - p3.y

    return (dx1 * dx2 + dy1 * dy2) /
           (Math.sqrt(dx1 * dx1 + dy1 * dy1) * Math.sqrt(dx2 * dx2 + dy2 * dy2))
  }

  private scaleLine(line: Line, scale: number) {
    const start = this.model.points[line.start]
    const end = this.model.points[line.end]

    const dx = (end.x - start.x) * scale
    const dy = (end.y - start.y) * scale

    end.x = start.x + dx
    end.y = start.y + dy
  }

  private makePerpendicular(line1: Line, line2: Line) {
    // 简化的垂直化实现
    const start = this.model.points[line1.start]
    const end = this.model.points[line1.end]

    // 计算line1的中垂线方向
    const dx = end.x - start.x
    const dy = end.y - start.y

    // 旋转90度
    const newDx = -dy
    const newDy = dx

    // 调整line2的方向
    const center = {
      x: (start.x + end.x) / 2,
      y: (start.y + end.y) / 2
    }

    const halfLength = this.calculateLineLength(line2) / 2

    this.model.points[line2.start].x = center.x - newDx / 2
    this.model.points[line2.start].y = center.y - newDy / 2
    this.model.points[line2.end].x = center.x + newDx / 2
    this.model.points[line2.end].y = center.y + newDy / 2
  }

  private resetModel() {
    // 重新加载模型数据
    this.loadModel()
  }

  private loadModel() {
    // 从资源加载JSON数据
    const jsonStr = $r('app.media.interactive_triangle_model').toString()
    const data = JSON.parse(jsonStr)
    this.model = data

    // 确保控制器已初始化
    if (this.controller) {
      this.redraw()
    }
  }

  private exportImage() {
    // 使用Canvas API导出图片
    // 实际实现需要使用canvas的toDataURL方法
    console.log('导出图片功能待实现')
  }
}

// 类型定义
interface InteractiveModel {
  description: string
  points: Record<string, Point>
  lines: Line[]
  constraints: Constraint[]
}

interface Point {
  x: number
  y: number
  draggable: boolean
  label: string
  color: string
}

interface Line {
  id: string
  start: string
  end: string
  color: string
  width: number
}

interface Constraint {
  type: string
  elements: string[]
  message: string
}