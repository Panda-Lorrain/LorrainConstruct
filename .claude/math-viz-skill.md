---
name: math-viz
description: |
  数学可视化技能，用于解答数学题，生成Manim几何动画（无音频版本）。
  核心工作流：数学分析 → HTML可视化 → 脚手架 → Manim代码 → 渲染验证
  触发条件：需要几何可视化、动态数学演示
---

# Math Viz - 数学可视化（无音频版）

## 核心工作流

```python
WORKFLOW = [
    # 步骤1: 数学建模
    {
        "step": 1,
        "name": "analyze_problem",
        "input": "题目图片/文本",
        "output": "math_analysis.md",
        "tasks": ["推导数学事实", "建立几何模型", "确定图形构建方法"]
    },

    # 步骤2: HTML可视化
    {
        "step": 2,
        "name": "html_visualization",
        "input": "math_analysis.md",
        "output": "数学_{日期}_{题目}.html",
        "tasks": ["SVG画图形", "展示画图过程", "标注关键要素"]
    },

    # 步骤3: 脚手架
    {
        "step": 3,
        "name": "scaffold",
        "input": "HTML内容",
        "output": "script.py (伪代码框架)",
        "template": "script_scaffold.py",
        "must_include": [
            "calculate_geometry() - 几何建模",
            "assert_geometry() - 几何验证(题目条件+精度) + 画布范围检查(边界+中心)",
            "COLORS - 颜色定义",
            "SCENES[] - 场景信息数组",
        ]
    },

    # 步骤4: 生成代码
    {
        "step": 4,
        "name": "implement",
        "input": "script.py脚手架 + HTML内容",
        "output": "完整的script.py",
        "rules": [
            "根据步骤2的内容实现每幕动画",
            "逐步展示，边画边讲解",
            "calculate_geometry()必须完整实现"
        ]
    },

    # 步骤5: 检查与渲染
    {
        "step": 5,
        "name": "check_and_render",
        "input": "script.py",
        "output": "动画文件",
        "command": "manim -pqh script.py MathScene",
        "check": ["代码结构检查", "几何正确性", "动画流畅"],
        "on_fail": "回到步骤4修改代码"
    }
]
```

---

## 步骤1：分析题目，推导数学事实

**目标**：建立正确的数学计算方法和流程，形成画出符合数学的图形的方法。

### 输出格式
```markdown
## 数学事实分析

### 已知条件
- 条件1：...
- 条件2：...

### 推导的事实
1. **事实名称**: 描述
   - 计算过程: ...
   - 数学表达: ...

### 图形构建方法
- 点的坐标: ...
- 边的关系: ...
- 圆/弧的定义: ...

### 需要证明的结论
- 结论1: ...
```

**注意**：所有证明题需要证明的结论，都可以作为已确立的**事实**来使用。

---

## 步骤2：HTML + SVG 可视化

**目标**：用 HTML + SVG 画出图形，展示画图过程和解答流程。

### 输出要求
- 文件命名：`数学_{日期}_{题目简述}.html`
- 包含：题目陈述、SVG 图形、分步解答、关键要素标注
- SVG 需要展示**画图过程**（如：先画三角形 → 再画圆 → 标注点）

---

## 步骤3：生成 script.py 脚手架

**输出**：`script.py`（包含基础结构的代码框架）

### 脚手架必须包含的部分

```python
from manim import *

class MathScene(Scene):
    """
    数学可视化场景 - 脚手架
    生成几何动画，逐步展示数学原理
    """

    # ========== 1. 颜色定义 ==========
    COLORS = {
        'background': '#1a1a2e',      # 深蓝背景
        'primary': '#4ecca3',          # 主色（青色）
        'secondary': '#e94560',        # 辅助色（红色）
        'highlight': '#ffc107',        # 高亮色（黄色）
        'text': '#ffffff',             # 文字白色
        'grid': '#2a2a4e',             # 网格线
    }

    # ========== 2. 场景信息数组 ==========
    # 格式: (场景号, 场景名, 时长秒数)
    # 注意：根据步骤2的内容确定场景划分和时长
    SCENES = [
        (1, "开场", 3.0),
        (2, "展示图形", 5.0),
        (3, "逐步证明", 8.0),
        # ... 根据需要添加
    ]

    # ========== 3. 几何计算函数 ==========
    def calculate_geometry(self):
        """
        计算所有几何元素的位置和属性

        从步骤2的HTML画图中提取信息，建立数学模型：
        - 所有点的坐标 (x, y) - ⚠️ 始终使用2D，z坐标始终为0
        - 边的长度和方程
        - 圆/弧的圆心和半径
        - 交点计算
        - 切线、法线等辅助线

        返回: dict 包含所有几何对象的数据
        """
        # TODO: AI根据题目几何关系实现
        geometry = {
            'points': {},      # {'A': (x, y), 'B': (x, y), ...}
            'lines': {},       # {'AB': {'start': A, 'end': B, 'length': L}, ...}
            'circles': {},     # {'circle1': {'center': O, 'radius': r}, ...}
            'arcs': {},        # 圆弧定义
        }
        return geometry

    # ========== 4. 几何验证函数 ==========
    def assert_geometry(self, geometry):
        """
        验证几何计算的正确性（最小验证原则）

        验证内容：
        1. 题目给定的事实（如：两条边相等，谁是谁的一半）
        2. 精度问题：使用相对误差比较，而非绝对相等
        3. 画布范围检查：确保图形在可视区域内
        4. 错误提示：所有assert必须用中文描述问题，包含具体数值和修复建议

        === 几何条件验证 ===
        基于题目给定的条件，编写最小但关键的验证：
        - 如果题目说 AB = BC，验证 |AB - BC| < epsilon
        - 如果题目说 E 是中点，验证 AE = EB（考虑浮点误差）
        - 如果题目说某角是直角，验证向量点积接近0
        - 如果题目给具体数值（如边长为5），验证计算结果匹配

        精度建议：
        - 相对误差：1e-6 或绝对误差 1e-4
        - 示例：assert abs(len_AB - len_BC) < 1e-4, "中文错误提示：AB长度不等于BC长度"

        === 画布范围验证算法 ===
        目标：确保整个图形在画布内，且位于视觉中心区域

        算法步骤（AI需要根据几何数据实现）：
        1. 计算所有几何元素的外接矩形 bounding_box
           - 遍历所有点、线、圆的边界点
           - 取最小x, 最大x, 最小y, 最大y

        2. 验证矩形在画布范围内（考虑边距）
           - 画布默认范围：FRAME_WIDTH=14.2, FRAME_HEIGHT=8
           - 建议边距：四周各留 0.5-1.0 单位
           - 验证：min_x > -7+margin 且 max_x < 7-margin
                   min_y > -4+margin 且 max_y < 4-margin

        3. 验证矩形中心在视觉中心区域
           - 画布中心：(0, 0)
           - 视觉中心区域：中心 ±20%（即 x∈[-1.4, 1.4], y∈[-0.8, 0.8]）
           - 计算矩形中心：(center_x, center_y) = ((min_x+max_x)/2, (min_y+max_y)/2)
           - 验证：center_x ∈ [-1.4, 1.4] 且 center_y ∈ [-0.8, 0.8]

        4. 如果图形超出范围，AI需要调整几何计算的缩放或平移
        """
        # === TODO: AI实现 - 基于题目条件的验证（失败时用中文报错）===
        pass

    # ========== 5. 图形元素定义 ==========
    def define_elements(self, geometry):
        """
        定义 Manim 图形对象（但不创建动画）

        为每一场景需要的图形元素预先定义，便于结构化调用：
        - 点、线、圆的基础对象
        - 高亮效果对象
        - 标注文字对象
        """
        # TODO: AI根据场景需求定义
        elements = {
            'points': {},      # Mobject 点对象
            'lines': {},       # Mobject 线对象
            'circles': {},     # Mobject 圆对象
            'labels': {},      # 标签文字
        }
        return elements

    # ========== 6. 构造主流程 ==========
    def construct(self):
        """主构造流程"""
        # 计算几何
        geometry = self.calculate_geometry()
        self.assert_geometry(geometry)
        elements = self.define_elements(geometry)

        # 设置背景
        self.camera.background_color = self.COLORS['background']

        # 按场景执行
        for scene_num, scene_name, duration in self.SCENES:
            self.play_scene(scene_num, scene_name, duration, elements, geometry)

    def play_scene(self, scene_num, scene_name, duration, elements, geometry):
        """
        播放单场景动画

        ========== 高亮规范 ==========
        - 提到某个边等于某个边 → 用动画高亮两条边
        - 提到某个点/圆 → 闪烁或放大高亮
        - 提到证明结论 → 用框或颜色强调

        ========== 绘制策略 ==========
        - 简单图形：直接显示，然后高亮关键部分
        - 复杂图形：逐步绘制，边画边讲解
        """
        # TODO: AI实现 - 根据步骤2的内容实现具体动画
        pass
```

---

## 步骤4：AI 生成最终代码

**输入**：
- 步骤2的 HTML 内容
- `script.py` 脚手架

**输出**：完整的 `script.py`

**AI 生成指导**：
1. 根据步骤2的内容实现每幕动画代码
2. 实现 `calculate_geometry()` 的具体计算
3. 实现 `assert_geometry()` 的验证逻辑
4. 为每幕实现 `play_scene()` 方法
5. 确保动画流畅，高亮时机正确
6. 逐步展示，边画边讲解数学原理

---

## 步骤5：代码检查与渲染

### 5.1 代码结构检查（必须）

在渲染之前，检查代码是否包含必要的函数和结构：

**检查内容**：
1. ✅ `calculate_geometry()` - 几何计算函数是否存在
2. ✅ `assert_geometry()` - 几何验证函数是否存在
3. ✅ `define_elements()` - 图形元素定义函数是否存在
4. ✅ 是否有继承 `Scene` 的类

### 5.2 渲染动画

#### 渲染命令

```bash
# 使用 manim 直接渲染
manim -pqh script.py MathScene

# 指定渲染质量
manim -pql script.py MathScene    # 480p15 (低质量，快速预览)
manim -pqm script.py MathScene    # 720p30 (中等质量)
manim -pqh script.py MathScene    # 1080p60 (高质量，默认)
manim -pqk script.py MathScene    # 4K (超高质量)

# -p 参数：渲染后自动打开播放器预览
```

### 验证内容
1. 几何图形是否正确（点、线、圆位置）
2. 高亮是否与讲解同步
3. 动画是否流畅
4. 逐步展示是否清晰

### 如果发现问题
- 回到步骤4修改代码
- 重新渲染验证

---

## 数学解题原则（绝对重要）

### ❌ 禁止使用坐标系
**绝不用坐标系来求解**，应该用各种定义和推理。

**错误示例**（坐标法）：
```
设B=(0,0), C=(5,0), A=(1.8, 2.4)...
面积 = ½ × 底 × 高
```

**正确示例**（几何推理）：
```
1. 由勾股定理：BC = √(AB² + AC²) = 5
2. 正方形性质：BE = BC = 5
3. 等积变换：S△ABE = S△ABC × (EB/BC) × sin(∠ABE)/sin(∠ABC)
4. 或用向量叉积、海伦公式等纯几何方法
```

**允许的可视化辅助**：
- 为了动画展示可以显示坐标，但解题过程不能用坐标计算
- 可以用几何画板的思路：旋转、平移、对称等变换

### 推荐的几何推理方法
1. **等积变换** - 同底等高、等底同高
2. **相似三角形** - 比例关系
3. **勾股定理** - 边长关系
4. **向量/叉积** - 纯几何意义的运算
5. **旋转/对称** - 几何变换

---

## 绕过LaTeX依赖（重要）

Manim默认需要LaTeX来渲染数学公式。如果不想安装LaTeX，**全部使用Text替代MathTex**：

```python
# ❌ 需要LaTeX
MathTex(r"BC^2 = AB^2 + AC^2")
MathTex(r"\frac{1}{2} \times 5")
MathTex("A")  # 甚至连字母都需要LaTeX

# ✅ 不需要LaTeX
Text("BC² = AB² + AC²", font_size=36)
Text("½ × 5", font_size=30)
Text("A", font_size=32)  # 用Text直接显示字母
```

**常用替换对照表**：

| 数学符号 | LaTeX写法 | 无LaTeX写法 |
|---------|----------|------------|
| 上标 | `x^2` | `x²` (直接输入Unicode) |
| 分数 | `\frac{1}{2}` | `½` 或 `1/2` |
| 度数 | `90^\circ` | `90°` |
| 平方厘米 | `\text{cm}^2` | `cm²` |
| 根号 | `\sqrt{25}` | `√25` |
| 角度 | `\angle A` | `∠A` |

**脚手架默认不使用MathTex**，如需数学公式请直接输入Unicode字符。

---

## 关键原则总结

| 原则 | 说明 |
|------|------|
| **数学先行** | 先建立正确的数学模型，再画图 |
| **逐步展示** | 边画边讲解，清晰展示过程 |
| **高亮对应** | 讲到什么，画面高亮什么 |
| **最小验证** | `assert_geometry` 验证题目条件(带精度) + 画布范围(边界+中心) |
| **逐步抽象** | 从 HTML 可视化 → Manim 代码 |

---

## Manim 常用 Mobjects 和动画

### 常用 Mobjects
```python
# 文本
Text("文本内容", font_size=36)

# 点
Dot(point=[x, y, 0], radius=0.1, color=WHITE)

# 线段
Line(start=[x1, y1, 0], end=[x2, y2, 0], stroke_width=2)

# 圆
Circle(radius=r, color=BLUE).move_to(center)

# 多边形
Polygon(A, B, C, color=GREEN, fill_opacity=0.3)

# 虚线
DashedVMobject(Circle(radius=r), num_dashes=20)
```

### 常用动画
```python
# 淡入淡出
FadeIn(mobject)
FadeOut(mobject)

# 创建动画
Create(mobject)

# 书写动画
Write(mobject)

# 移动
mobject.animate.shift([dx, dy, 0])
mobject.animate.move_to(target_position)

# 缩放
mobject.animate.scale(2)
mobject.animate.scale(0.5)

# 颜色变化
mobject.animate.set_color(RED)

# 组合动画
self.play(
    FadeIn(obj1),
    Create(obj2),
    run_time=2
)

# 顺序动画
self.play(FadeIn(obj1), run_time=1)
self.play(FadeIn(obj2), run_time=1)

# 等待
self.wait(1.5)
```

### 高亮效果
```python
# 线条高亮（加粗）
line.animate.set_stroke(width=6, color=YELLOW)

# 恢复原样
line.animate.set_stroke(width=2, color=BLUE)

# 点放大高亮
dot.animate.scale(1.5).set_color(RED)
dot.animate.scale(0.67).set_color(BLACK)  # 恢复
```

---

## 画布和坐标系

### 画布配置
```python
# 常用配置
config.pixel_width = 1920     # 横屏宽度
config.pixel_height = 1080    # 横屏高度
config.frame_rate = 60        # 帧率

# 竖屏配置（9:16）
config.pixel_width = 1080
config.pixel_height = 1920
```

### 坐标系
- Manim 使用 3D 坐标系，但本脚手架只使用 2D
- 所有点格式：`(x, y, 0)`，z 坐标始终为 0
- 原点 `(0, 0, 0)` 在画布中心
- x 轴向右为正，y 轴向上为正
- 建议将几何图形放在 `(-5, 5) × (-4, 4)` 区域内

### 定位辅助
```python
# 相对定位
text.next_to(point, RIGHT, buff=0.5)  # 在点右侧
text.next_to(point, UP, buff=0.5)     # 在点上方
text.next_to(point, DOWN, buff=0.5)   # 在点下方

# 边缘定位
text.to_edge(LEFT)      # 左边缘
text.to_edge(RIGHT)     # 右边缘
text.to_edge(UP)       # 上边缘
text.to_edge(DOWN)     # 下边缘

# 绝对定位
text.move_to([x, y, 0])
```
