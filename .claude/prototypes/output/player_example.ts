
// HarmonyOS 播放器使用示例
import { AnimationPackage } from './animation_types'

@Component
struct MathAnimationPlayer {
  private animationData: AnimationPackage = null
  private currentScene: number = 0
  private progress: number = 0
  private controller: AnimationController = null

  aboutToAppear() {
    // 加载动画数据
    this.loadAnimationData()
    this.controller = new AnimationController()
  }

  private loadAnimationData() {
    // 从资源包加载 JSON
    const jsonStr = $r('app.media.triangle_proof_animation').toString()
    this.animationData = JSON.parse(jsonStr)
  }

  private render() {
    if (!this.animationData || this.currentScene >= this.animationData.scenes.length) {
      return
    }

    const scene = this.animationData.scenes[this.currentScene]
    const ctx = this.getContext()

    // 清空画布
    ctx.clearRect(0, 0, 800, 600)

    // 绘制背景
    ctx.fillStyle = '#1e1e1e'
    ctx.fillRect(0, 0, 800, 600)

    // 坐标转换
    const originX = 400, originY = 300, scale = 50

    // 绘制几何元素
    for (const pointName of scene.elements.points) {
      const point = this.animationData.geometry.points[pointName]
      const x = originX + point.x * scale
      const y = originY - point.y * scale

      // 绘制点
      ctx.fillStyle = '#ffffff'
      ctx.beginPath()
      ctx.arc(x, y, 4, 0, Math.PI * 2)
      ctx.fill()

      // 绘制标签
      ctx.fillStyle = '#ffffff'
      ctx.fillText(pointName, x + 8, y - 8)
    }

    // 执行动画
    for (const anim of scene.animations) {
      this.playAnimation(anim, this.progress, ctx)
    }
  }

  private playAnimation(anim: AnimationData, progress: number, ctx: CanvasRenderingContext2D) {
    switch (anim.type) {
      case 'LineAnimation':
        this.drawLineAnimation(anim, progress, ctx)
        break
      case 'PulseAnimation':
        this.playPulseAnimation(anim, progress, ctx)
        break
      // 其他动画类型...
    }
  }

  private drawLineAnimation(anim: AnimationData, progress: number, ctx: CanvasRenderingContext2D) {
    const line = this.animationData.geometry.lines[anim.target]
    const start = line.start.split(',').map(Number)
    const end = line.end.split(',').map(Number)

    // 计算当前绘制位置
    const currentX = start[0] + (end[0] - start[0]) * progress
    const currentY = start[1] + (end[1] - start[1]) * progress

    const originX = 400, originY = 300, scale = 50

    // 绘制线条
    ctx.strokeStyle = anim.params.color || '#00c6ff'
    ctx.lineWidth = anim.params.width || 2
    ctx.beginPath()
    ctx.moveTo(originX + start[0] * scale, originY - start[1] * scale)
    ctx.lineTo(originX + currentX * scale, originY - currentY * scale)
    ctx.stroke()
  }
}
