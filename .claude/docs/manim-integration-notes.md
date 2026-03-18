# Manim Integration Notes

本文档记录了对 Manim 社区版的学习分析，及其与 math-viz 脚手架的集成思路。

---

## 1. Manim 核心概念

### 1.1 基本架构

Manim 是一个基于 Python 的数学动画引擎，核心组件包括：

```python
from manim import *

class MyScene(Scene):
    def construct(self):
        # 在 construct 方法中编写动画代码
        circle = Circle()
        self.play(Create(circle))
```

**关键类和方法：**

| 组件 | Manim 名称 | math-viz 对应 |
|------|-----------|---------------|
| 场景容器 | `Scene` | `MathVisualization` |
| 几何对象 | `Mobject` | `Point`, `Line`, `Circle` |
| 动画执行 | `self.play()` | 各个 `draw_*` / `animate_*` 方法 |
| 坐标系统 | 默认中心为原点 | `to_screen_coords()` / `to_math_coords()` |

---

## 2. Manim 的几何对象系统

### 2.1 基础几何类

Manim 的几何对象继承自 `Mobject` 类：

```python
# 点
dot = Dot(point=[1, 1, 0])

# 线
line = Line(start=[-1, 0, 0], end=[1, 0, 0])

# 圆
circle = Circle(radius=1, color=BLUE)

# 正方形
square = Square(side_length=2, color=RED)

# 三角形
triangle = Triangle()
```

### 2.2 Manim 坐标系统

Manim 使用三维坐标系 (x, y, z)，平面动画中 z=0：
- 原点在画布中心
- x 向右为正
- y 向上为正
- 默认画布尺寸：FRAME_WIDTH=14.2, FRAME_HEIGHT=8.0

**与 math-viz 的对比：**

| 特性 | Manim | math-viz |
|------|--------|----------|
| 坐标原点 | 画布中心 | 可配置 (ORIGIN_X, ORIGIN_Y) |
| 缩放比例 | 无内置缩放 | SCALE 参数 (1单位=50像素) |
| Y轴方向 | 向上为正 | 向上为正 (通过转换公式实现) |
| 维度 | 3D | 2D (可扩展) |

---

## 3. Manim 的动画系统

### 3.1 核心动画类型

```python
# 创建动画
self.play(Create(circle))           # 从无到有绘制
self.play(Write(text))             # 逐字书写
self.play(DrawBorderThenFill(rectangle))  # 先边框后填充

# 变换动画
self.play(Transform(square, circle))         # 平滑变换
self.play(ReplacementTransform(square, circle))  # 替换

# 淡入淡出
self.play(FadeIn(circle))
self.play(FadeOut(circle))

# 移动和旋转
self.play(circle.animate.shift(RIGHT))
self.play(circle.animate.rotate(PI))

# 指示动画
self.play(Indicate(circle))        # 闪烁高亮
self.play(FocusOn(circle))        # 镜头聚焦
```

### 3.2 `.animate` 语法糖

```python
# 传统方式
circle = Circle()
self.play(circle.shift(RIGHT))
self.play(circle.set_color(RED))

# .animate 语法 - 连续动画
self.play(circle.animate.shift(RIGHT).set_color(RED))
```

### 3.3 与 math-viz 的动画映射

| 动画目的 | Manim | math-viz (待实现) |
|-----------|--------|-------------------|
| 逐条画线 | `Create(line)` | `animate_line(line, duration)` |
| 高亮显示 | `Indicate(obj)` | `highlight_line(line_name, color)` |
| 变形 | `Transform(a, b)` | 需新增 |
| 淡入 | `FadeIn(obj)` | `fade_in(type, name)` |
| 淡出 | `FadeOut(obj)` | `fade_out(type, name)` |

---

## 4. Manim 的场景结构

### 4.1 Scene 类核心方法

```python
class Scene:
    def construct(self):
        """主构造方法 - 所有动画代码在此"""
        pass

    def play(self, *animations, **kwargs):
        """执行动画"""
        pass

    def add(self, *mobjects):
        """直接添加对象到场景（无动画）"""
        pass

    def remove(self, *mobjects):
        """从场景移除对象"""
        pass

    def wait(self, duration=1):
        """等待指定时间"""
        pass
```

### 4.2 与 math-viz construct() 的对应

```python
# math-viz 脚手架
def construct(self):
    geometry = self.calculate_geometry()
    self.assert_geometry(geometry)
    elements = self.define_elements(geometry)

    self.set_background(self.COLORS['background'])

    for scene in self.SCENES:
        self.play_scene(scene.num, scene.name, scene.duration, elements, geometry)

# Manim 方式
def construct(self):
    circle = Circle()
    self.play(Create(circle))
    self.wait(1)
```

**核心差异：**
- math-viz 显式分离了"场景信息" (SCENES数组)
- Manim 的 construct() 是线性的，通过 `wait()` 和 `self.play()` 控制流程
- math-viz 的结构更适合 AI 按照场景脚本生成代码

---

## 5. 集成方案分析

### 方案 A: 直接使用 Manim (Python 环境)

**优点：**
- 成熟的动画引擎，功能丰富
- 社区支持完善，文档齐全
- 可以直接输出视频文件

**缺点：**
- 需要运行 Python 环境
- 与 HarmonyOS/鸿蒙平台集成困难
- 输出为视频，非实时渲染

**适用场景：**
- 生成教学视频
- 离线动画渲染
- 后台服务生成内容

### 方案 B: Manim 风格的 HarmonyOS 实现

**优点：**
- 原生鸿蒙应用，实时渲染
- 与项目现有技术栈一致
- 可以交互式体验

**缺点：**
- 需要重新实现大量动画逻辑
- 开发成本高

**实现思路：**
```typescript
// HarmonyOS Canvas + ArkTS
class ManimScene {
  private canvas: CanvasRenderingContext2D

  // 对应 Manim 的 self.play()
  play(animation: Animation) {
    animation.start(this.canvas)
    this.waitFor(animation.duration)
  }

  // 对应 Manim 的 Mobject
  abstract class Mobject {
    abstract draw(ctx: CanvasRenderingContext2D)
  }

  // 对应 Create 动画
  class CreateAnimation extends Animation {
    target: Mobject
    duration: number

    draw(ctx: CanvasRenderingContext2D, progress: number) {
      // 根据进度逐步绘制
    }
  }
}
```

### 方案 C: 混合方案 - Python 生成，鸿蒙播放

**架构：**
```
[数学题] → [AI分析] → [math-viz scaffold]
                         ↓
                  [Python/Manim] 生成视频
                         ↓
              [鸿蒙应用] 加载并播放
```

**优点：**
- 利用 Manim 的成熟功能
- 鸿蒙应用专注播放和交互
- 可以预先生成资源包

**缺点：**
- 需要两套代码栈
- 视频格式不够灵活

---

## 6. 推荐集成路径

### 阶段 1: 理论验证 (当前阶段)
- 完善 math-viz 脚手架
- 创建更多示例 (几何证明、函数图像等)
- 建立 Python 版本原型

### 阶段 2: Manim 原型
```python
from manim import *

class IsoscelesTriangleProof(Scene):
    def construct(self):
        # 场景1: 展示等腰三角形
        A = [0, 3, 0]
        B = [-2, 0, 0]
        C = [2, 0, 0]

        ab = Line(A, B)
        ac = Line(A, C)
        bc = Line(B, C)

        self.play(Create(ab), Create(ac), Create(bc))
        self.wait(1)

        # 场景2: 绘制中线 AD
        D = [0, 0, 0]
        ad = Line(A, D)
        self.play(Create(ad))
        self.wait(1)
```

### 阶段 3: HarmonyOS 实现
- 参考 Manim 的动画原理
- 使用鸿蒙 Canvas 绘制
- 实现关键动画类型 (Create, Transform, FadeIn 等)

---

## 7. math-viz 与 Manim 的核心差异总结

| 特性 | math-viz | Manim |
|------|-----------|-------|
| **设计目标** | AI 辅助教学可视化 | 专业数学视频制作 |
| **场景结构** | SCENES 数组显式定义 | construct() 线性控制 |
| **坐标转换** | 显式转换方法 | 内置坐标系 |
| **几何验证** | assert_geometry() 严格验证 | 依赖用户自行验证 |
| **渲染目标** | 适配多种平台 | 输出视频文件 |
| **代码风格** | 脚手架 + 填充 | 直接编写 |

---

## 8. 下一步行动

1. **完善 math-viz 脚手架**
   - 添加更多几何对象 (Arc, Angle 等)
   - 实现动画基类

2. **创建 Manim 原型**
   - 用 Manim 重写几何证明示例
   - 对比两种方案的代码差异

3. **评估 HarmonyOS Canvas API**
   - 研究鸿蒙 Canvas 动画能力
   - 设计适合鸿蒙的实现方案

4. **决策点**
   - 选择最终集成方案 (A/B/C)
   - 制定详细开发计划
