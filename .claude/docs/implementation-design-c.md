# 方案 C 实现设计文档

## 概述

采用混合方案 - Python 生成，鸿蒙播放。此方案利用 Manim 的设计理念，但适配 HarmonyOS 的 Canvas API。

## 核心设计

### 1. 架构分层

```
┌─────────────────────────────────────────┐
│              HarmonyOS 应用              │
│  ┌─────────────────────────────────────┐ │
│  │         动画播放器组件              │ │
│  │  • Canvas 绘图                      │ │
│  │  • 帧率控制 (60fps)                │ │
│  │  • 手势识别 (缩放、平移)            │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
               ↑ 使用预生成动画数据
┌─────────────────────────────────────────┐
│            动画数据包 (JSON)             │
│  ┌─────────────────────────────────────┐ │
│  │ 场景定义                            │ │
│  │ 元素数据                            │ │
│  │ 动画序列                            │ │
│  │ 时间轴信息                          │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
               ↑ 生成于 Python 端
┌─────────────────────────────────────────┐
│            Python 生成工具              │
│  ┌─────────────────────────────────────┐ │
│  │ math-viz 脚手架 + Manim 理念       │ │
│  │ • 几何计算                          │ │
│  │ • 场景脚本解析                      │ │
│  │ • 动画序列生成                      │ │
│  │ • JSON 序列化                       │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### 2. 动画系统设计

#### 2.1 动画类型映射

| Manim 动画 | HarmonyOS 实现 | 特点 |
|------------|----------------|------|
| `Create` | `LineAnimation` | 逐步绘制线条 |
| `Transform` | `TransformAnimation` | 平滑形状变换 |
| `FadeIn` | `OpacityAnimation` | 渐显效果 |
| `FadeOut` | `OpacityAnimation` | 渐隐效果 |
| `Indicate` | `PulseAnimation` | 脉冲高亮 |
| `Write` | `TextAnimation` | 逐字书写 |

#### 2.2 核心动画类

```typescript
// HarmonyOS Canvas 实现
class Animation {
  duration: number
  startTime: number
  running: boolean

  abstract update(progress: number): void
  abstract draw(ctx: CanvasRenderingContext2D): void
}

class LineAnimation extends Animation {
  line: Line

  update(progress: number) {
    // 根据进度计算当前绘制位置
    const currentEnd = this.line.interpolate(progress)
    // 绘制到当前位置
  }
}

class PulseAnimation extends Animation {
  target: CanvasElement
  color: string

  update(progress: number) {
    // 使用正弦函数创建脉冲效果
    const scale = 1 + Math.sin(progress * Math.PI) * 0.2
    // 应用缩放和高亮
  }
}
```

### 3. 数据结构设计

#### 3.1 场景数据 JSON 格式

```json
{
  "metadata": {
    "title": "等腰三角形证明",
    "version": "1.0",
    "duration": 20.0
  },
  "geometry": {
    "points": {
      "A": {"x": 0, "y": 3},
      "B": {"x": -2, "y": 0},
      "C": {"x": 2, "y": 0},
      "D": {"x": 0, "y": 0}
    },
    "lines": {
      "AB": {"start": "A", "end": "B"},
      "AC": {"start": "A", "end": "C"},
      "BC": {"start": "B", "end": "C"},
      "AD": {"start": "A", "end": "D"}
    }
  },
  "scenes": [
    {
      "num": 1,
      "name": "展示等腰三角形",
      "duration": 5.0,
      "animations": [
        {
          "type": "LineAnimation",
          "target": "AB",
          "duration": 1.0
        },
        {
          "type": "LineAnimation",
          "target": "AC",
          "duration": 1.0
        },
        {
          "type": "LineAnimation",
          "target": "BC",
          "duration": 1.0
        }
      ]
    },
    {
      "num": 2,
      "name": "标记中点",
      "duration": 4.0,
      "animations": [
        {
          "type": "PointAnimation",
          "target": "D",
          "color": "#FFD700",
          "duration": 0.5
        }
      ]
    }
  ]
}
```

### 4. Python 生成工具架构

#### 4.1 核心模块

```python
# 生成器主类
class AnimationGenerator:
    def __init__(self, visualization: MathVisualization):
        self.viz = visualization

    def generate_animation_data(self) -> dict:
        """生成动画数据"""
        data = {
            "metadata": self._generate_metadata(),
            "geometry": self.viz.geometry,
            "scenes": []
        }

        for scene in self.viz.SCENES:
            scene_data = self._generate_scene_data(scene)
            data["scenes"].append(scene_data)

        return data

    def export_to_json(self, filepath: str):
        """导出为 JSON 文件"""
        data = self.generate_animation_data()
        with open(filepath, 'w') as f:
            json.dump(data, f, indent=2)
```

#### 4.2 动画序列生成

```python
class AnimationSequence:
    def __init__(self, scene):
        self.scene = scene
        self.animations = []

    def create_animation(self, element, animation_type: str, **kwargs):
        """创建动画"""
        if animation_type == "line_create":
            anim = LineCreate(element, **kwargs)
        elif animation_type == "transform":
            anim = TransformAnimation(element, **kwargs)
        elif animation_type == "indicate":
            anim = IndicateAnimation(element, **kwargs)

        self.animations.append(anim)
        return anim
```

### 5. HarmonyOS 播放器实现

#### 5.1 播放器组件

```typescript
@Component
struct MathAnimationPlayer {
  @State private scenes: SceneData[] = []
  @State private currentScene: number = 0
  @State private progress: number = 0
  private canvasContext: CanvasRenderingContext2D = null

  aboutToAppear() {
    // 加载动画数据
    this.loadAnimationData()
  }

  private loadAnimationData() {
    // 从资源包加载 JSON
    const data = JSON.parse(this.resources.get('animations/triangle_proof.json'))
    this.scenes = data.scenes
  }

  private renderScene() {
    const scene = this.scenes[this.currentScene]

    // 清空画布
    this.canvasContext.clearRect(0, 0, width, height)

    // 绘制背景
    this.drawBackground()

    // 执行场景动画
    for (const anim of scene.animations) {
      anim.update(this.progress)
      anim.draw(this.canvasContext)
    }
  }

  // 手势处理
  onPan(event: PanEvent) {
    // 平移视图
  }

  onPinch(event: PinchEvent) {
    // 缩放视图
  }
}
```

#### 5.2 动画控制器

```typescript
class AnimationController {
  private startTime: number = 0
  private isPlaying: boolean = false

  start() {
    this.isPlaying = true
    this.startTime = Date.now()
    this.animate()
  }

  private animate() {
    if (!this.isPlaying) return

    const currentTime = Date.now()
    const elapsed = currentTime - this.startTime

    // 更新进度
    this.updateProgress(elapsed)

    // 继续动画
    requestAnimationFrame(() => this.animate())
  }

  private updateProgress(elapsed: number) {
    const scene = this.getCurrentScene()
    const progress = Math.min(elapsed / scene.duration, 1)

    // 更新 UI
    this.updateUI(progress)

    if (progress >= 1) {
      this.nextScene()
    }
  }
}
```

### 6. 性能优化

#### 6.1 数据压缩

- 使用二进制格式存储动画数据
- 差分编码存储坐标变化
- 去除冗余数据

#### 6.2 渲染优化

- 使用 Canvas 2D 的高效绘制 API
- 避免不必要的重绘
- 使用离屏 Canvas 预渲染静态元素

#### 6.3 内存管理

- 动态加载场景数据
- 及时释放已播放的动画资源
- 使用对象池管理动画对象

### 7. 扩展性设计

#### 7.1 插件系统

```typescript
// 动画插件接口
interface AnimationPlugin {
  name: string
  create(element: CanvasElement, options: any): Animation
}

// 注册新动画类型
AnimationRegistry.register('new_animation', NewAnimationPlugin)
```

#### 7.2 主题系统

```json
{
  "themes": {
    "default": {
      "background": "#1e1e1e",
      "primary": "#00c6ff",
      "secondary": "#ff006e"
    },
    "light": {
      "background": "#ffffff",
      "primary": "#0066cc",
      "secondary": "#cc0000"
    }
  }
}
```

### 8. 实施计划

#### 阶段 1：核心功能（2周）
- [ ] 实现 Python 生成器
- [ ] 定义 JSON 数据格式
- [ ] 实现基础动画类型
- [ ] 创建播放器原型

#### 阶段 2：功能完善（3周）
- [ ] 添加手势支持
- [ ] 实现播放控制
- [ ] 性能优化
- [ ] 单元测试

#### 阶段 3：高级功能（2周）
- [ ] 主题系统
- [ ] 插件架构
- [ ] 播放列表功能
- [ ] 文档和示例

### 9. 风险评估

#### 高风险
- **性能问题**：复杂动画可能导致卡顿
  - 缓解：使用性能监控，优化渲染逻辑

#### 中风险
- **兼容性**：不同 HarmonyOS 版本的 API 差异
  - 缓解：使用兼容层，充分测试

#### 低风险
- **数据大小**：动画文件可能较大
  - 缓解：压缩算法，流式加载

### 10. 成功指标

- 动画流畅度 > 50fps
- 文件大小 < 1MB（每个中等复杂度动画）
- 响应时间 < 100ms（用户交互）
- 内存占用 < 50MB