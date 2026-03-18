"""
增强版数学可视化 - 融合 Manim 设计理念的实现

结合 skills-main/math-viz 的结构和 Manim 的动画系统
目标：创建一个适合 HarmonyOS 的轻量级动画引擎
"""

from dataclasses import dataclass
from typing import Dict, List, Tuple, Optional
import math
import time
import threading


@dataclass
class Point:
    """二维点"""
    x: float
    y: float

    def __add__(self, other):
        return Point(self.x + other.x, self.y + other.y)

    def __sub__(self, other):
        return Point(self.x - other.x, self.y - other.y)

    def __mul__(self, scalar):
        return Point(self.x * scalar, self.y * scalar)

    def distance_to(self, other):
        """计算到另一点的距离"""
        return math.sqrt((self.x - other.x) ** 2 + (self.y - other.y) ** 2)


@dataclass
class Line:
    """线段"""
    start: Point
    end: Point
    length: float = 0.0

    def __post_init__(self):
        self.length = self.start.distance_to(self.end)

    def midpoint(self):
        """返回中点"""
        return Point((self.start.x + self.end.x) / 2, (self.start.y + self.end.y) / 2)

    def direction(self):
        """返回方向向量"""
        dx = self.end.x - self.start.x
        dy = self.end.y - self.start.y
        length = math.sqrt(dx * dx + dy * dy)
        if length == 0:
            return Point(0, 0)
        return Point(dx / length, dy / length)


@dataclass
class Circle:
    """圆"""
    center: Point
    radius: float

    def contains(self, point: Point):
        """判断点是否在圆上"""
        return abs(self.center.distance_to(point) - self.radius) < 1e-6


@dataclass
class SceneInfo:
    """场景信息"""
    num: int
    name: str
    duration: float


class Animation:
    """动画基类（模仿 Manim 的设计）"""
    def __init__(self, duration: float):
        self.duration = duration
        self.start_time = 0
        self.running = False

    def start(self, start_time: float):
        """开始动画"""
        self.start_time = start_time
        self.running = True

    def update(self, current_time: float) -> bool:
        """
        更新动画状态
        返回 False 表示动画结束
        """
        if not self.running:
            return False
        return current_time - self.start_time < self.duration

    def get_progress(self, current_time: float) -> float:
        """获取动画进度（0.0 到 1.0）"""
        if not self.running:
            return 1.0
        elapsed = current_time - self.start_time
        return min(1.0, max(0.0, elapsed / self.duration))


class CreateAnimation(Animation):
    """创建动画（模仿 Manim 的 Create）"""
    def __init__(self, element, duration: float = 1.0):
        super().__init__(duration)
        self.element = element

    def draw(self, ctx, progress: float):
        """根据进度绘制元素"""
        # 渐显效果
        opacity = min(1.0, progress * 2)
        ctx.globalAlpha = opacity
        ctx.lineWidth = 2 * (1.0 - (1.0 - progress) * 0.5)  # 线宽逐渐增加
        self._draw_element(ctx, progress)
        ctx.globalAlpha = 1.0

    def _draw_element(self, ctx, progress):
        """子类实现具体的绘制逻辑"""
        pass


class LineCreate(CreateAnimation):
    """线条创建动画"""
    def _draw_element(self, ctx, progress):
        """逐步绘制线条"""
        line = self.element
        # 计算当前绘制的终点
        dx = line.end.x - line.start.x
        dy = line.end.y - line.start.y
        current_x = line.start.x + dx * progress
        current_y = line.start.y + dy * progress

        start_screen = line.start.to_screen_coords(ctx.canvas)
        end_screen = Point(current_x, current_y).to_screen_coords(ctx.canvas)

        ctx.beginPath()
        ctx.moveTo(start_screen[0], start_screen[1])
        ctx.lineTo(end_screen[0], end_screen[1])
        ctx.stroke()


class TransformAnimation(Animation):
    """变换动画（模仿 Manim 的 Transform）"""
    def __init__(self, from_element, to_element, duration: float = 1.0):
        super().__init__(duration)
        self.from_element = from_element
        self.to_element = to_element

    def draw(self, ctx, progress: float):
        """平滑变换动画"""
        # 使用插值实现平滑变换
        if progress < 0.5:
            # 前半段：淡出 from_element
            opacity = 1.0 - progress * 2
            self._draw_with_opacity(ctx, self.from_element, opacity)
        else:
            # 后半段：淡入 to_element
            opacity = (progress - 0.5) * 2
            self._draw_with_opacity(ctx, self.to_element, opacity)

    def _draw_with_opacity(self, ctx, element, opacity):
        """带透明度的绘制"""
        ctx.globalAlpha = opacity
        element.draw(ctx)
        ctx.globalAlpha = 1.0


class IndicateAnimation(Animation):
    """高亮动画（模仿 Manim 的 Indicate）"""
    def __init__(self, element, color: str = "#FFD700", duration: float = 1.0):
        super().__init__(duration)
        self.element = element
        self.color = color
        self.pulse_count = 3  # 脉冲次数

    def draw(self, ctx, progress: float):
        """闪烁高亮效果"""
        # 使用正弦函数创建脉冲效果
        pulse = math.sin(progress * math.pi * self.pulse_count)
        scale = 1.0 + pulse * 0.2  # 缩放范围 0.8 到 1.2

        # 保存当前状态
        ctx.save()

        # 应用缩放
        if hasattr(self.element, 'center'):
            center = self.element.center.to_screen_coords(ctx.canvas)
            ctx.translate(center[0], center[1])
            ctx.scale(scale, scale)
            ctx.translate(-center[0], -center[1])

        # 绘制高亮
        original_color = ctx.strokeStyle
        ctx.strokeStyle = self.color
        ctx.lineWidth = 4
        self.element.draw(ctx)
        ctx.strokeStyle = original_color
        ctx.lineWidth = 2

        # 恢复状态
        ctx.restore()


class ManimStyleMathVisualization:
    """
    Manim 风格的数学可视化

    融合了 Manim 的动画理念和 math-viz 的结构化方法
    """

    # 颜色定义（参考 Manim 默认配色）
    COLORS = {
        'background': '#1e1e1e',      # 深灰背景
        'primary': '#00c6ff',          # 主色（浅蓝）
        'secondary': '#ff006e',        # 辅助色（粉红）
        'highlight': '#ffbe0b',        # 高亮色（黄色）
        'text': '#ffffff',             # 文字白色
        'grid': '#2a2a2e',            # 网格线
        'point': '#ffffff',           # 点颜色
        'line': '#00c6ff',            # 线颜色
        'circle': '#ff006e',          # 圆颜色
    }

    def __init__(self, canvas_width: int = 800, canvas_height: int = 600):
        """初始化"""
        self.canvas_width = canvas_width
        self.canvas_height = canvas_height
        self.origin_x = canvas_width // 2
        self.origin_y = canvas_height // 2
        self.scale = 50.0  # 1数学单位 = 50像素

        # 场景信息
        self.scenes: List[SceneInfo] = []
        self.geometry = {}
        self.elements = {}

        # 动画管理
        self.animations = []
        self.current_scene = None
        self.start_time = 0

    def to_screen_coords(self, math_point: Point) -> Tuple[float, float]:
        """数学坐标转屏幕坐标"""
        screen_x = self.origin_x + math_point.x * self.scale
        screen_y = self.origin_y - math_point.y * self.scale
        return (screen_x, screen_y)

    def draw_line_with_animation(self, line: Line, ctx, progress: float):
        """带动画的线条绘制"""
        current_x = line.start.x + (line.end.x - line.start.x) * progress
        current_y = line.start.y + (line.end.y - line.start.y) * progress
        current_point = Point(current_x, current_y)

        start_screen = self.to_screen_coords(line.start)
        end_screen = self.to_screen_coords(current_point)

        ctx.beginPath()
        ctx.moveTo(start_screen[0], start_screen[1])
        ctx.lineTo(end_screen[0], end_screen[1])
        ctx.stroke()

    def create_line_animation(self, line: Line, duration: float = 1.0) -> CreateAnimation:
        """创建线条动画"""
        return LineCreate(line, duration)

    def create_transform_animation(self, from_line: Line, to_line: Line, duration: float = 1.0) -> TransformAnimation:
        """创建变换动画"""
        return TransformAnimation(from_line, to_line, duration)

    def create_indicate_animation(self, line: Line, color: str = None, duration: float = 1.0) -> IndicateAnimation:
        """创建高亮动画"""
        return IndicateAnimation(line, color or self.COLORS['highlight'], duration)

    def play_scene(self, scene_num: int, scene_name: str, duration: float, ctx):
        """播放单场景动画"""
        print(f"播放场景 {scene_num}: {scene_name}")

        start_time = time.time()
        scene_animations = []

        # 根据场景创建动画
        if scene_num == 1:
            # 场景1：展示等腰三角形
            ab = self.geometry['lines']['AB']
            ac = self.geometry['lines']['AC']
            bc = self.geometry['lines']['BC']

            scene_animations.extend([
                self.create_line_animation(ab, 1.0),
                self.create_line_animation(ac, 1.0),
                self.create_line_animation(bc, 1.0),
            ])

        elif scene_num == 2:
            # 场景2：标记中点
            bd = self.geometry['lines']['BD']
            dc = self.geometry['lines']['DC']

            scene_animations.extend([
                self.create_indicate_animation(bd, self.COLORS['grid'], 2.0),
                self.create_indicate_animation(dc, self.COLORS['grid'], 2.0),
            ])

        elif scene_num == 3:
            # 场景3：高亮等腰
            ab = self.geometry['lines']['AB']
            ac = self.geometry['lines']['AC']

            scene_animations.extend([
                self.create_indicate_animation(ab, self.COLORS['secondary'], 2.0),
                self.create_indicate_animation(ac, self.COLORS['secondary'], 2.0),
            ])

        elif scene_num == 4:
            # 场景4：绘制中线
            ad = self.geometry['lines']['AD']
            scene_animations.append(self.create_line_animation(ad, 1.5))

        elif scene_num == 5:
            # 场景5：证明垂直
            ad = self.geometry['lines']['AD']
            bc = self.geometry['lines']['BC']

            scene_animations.extend([
                self.create_indicate_animation(ad, self.COLORS['secondary'], 2.0),
                self.create_indicate_animation(bc, self.COLORS['secondary'], 2.0),
            ])

        # 执行场景动画
        for anim in scene_animations:
            anim.start(start_time)
            self.animations.append(anim)

        # 等待场景结束
        while True:
            current_time = time.time()
            current_progress = (current_time - start_time) / duration

            if current_progress >= 1.0:
                break

            # 更新和绘制所有动画
            self.update_animations(current_time, ctx)
            time.sleep(0.033)  # 约30fps

        # 清理完成的动画
        self.animations = [anim for anim in self.animations if anim.running]

    def update_animations(self, current_time: float, ctx):
        """更新所有动画"""
        for anim in self.animations[:]:  # 使用副本，因为列表可能被修改
            if not anim.update(current_time):
                # 动画结束
                anim.running = False
                continue

            # 绘制动画
            progress = anim.get_progress(current_time)
            if hasattr(anim, 'draw'):
                anim.draw(ctx, progress)


class IsoscelesTriangleProof(ManimStyleMathVisualization):
    """等腰三角形证明实现"""

    SCENES = [
        SceneInfo(1, "展示等腰三角形", 5.0),
        SceneInfo(2, "标记中点", 4.0),
        SceneInfo(3, "高亮等腰", 4.0),
        SceneInfo(4, "绘制中线", 3.0),
        SceneInfo(5, "证明垂直", 4.0),
    ]

    def calculate_geometry(self):
        """计算几何元素"""
        # 定义点
        A = Point(0, 3)
        B = Point(-2, 0)
        C = Point(2, 0)
        D = Point(0, 0)  # BC 中点

        # 定义线
        AB = Line(A, B)
        AC = Line(A, C)
        BC = Line(B, C)
        BD = Line(B, D)
        DC = Line(D, C)
        AD = Line(A, D)

        self.geometry = {
            'points': {
                'A': A,
                'B': B,
                'C': C,
                'D': D,
            },
            'lines': {
                'AB': AB,
                'AC': AC,
                'BC': BC,
                'BD': BD,
                'DC': DC,
                'AD': AD,
            },
            'circles': {},
            'arcs': {},
        }

    def assert_geometry(self):
        """验证几何计算"""
        epsilon = 1e-4

        # 验证 AB = AC
        len_ab = self.geometry['lines']['AB'].length
        len_ac = self.geometry['lines']['AC'].length
        assert abs(len_ab - len_ac) < epsilon, (
            f"几何验证失败：AB长度({len_ab:.4f})不等于AC长度({len_ac:.4f})"
        )

        # 验证 D 是 BC 中点
        len_bd = self.geometry['lines']['BD'].length
        len_dc = self.geometry['lines']['DC'].length
        assert abs(len_bd - len_dc) < epsilon, (
            f"几何验证失败：D不是BC中点，BD({len_bd:.4f}) != DC({len_dc:.4f})"
        )

        # 验证 AD ⊥ BC
        AD = self.geometry['lines']['AD']
        BC = self.geometry['lines']['BC']
        dot_product = (AD.end.x - AD.start.x) * (BC.end.x - BC.start.x) + \
                    (AD.end.y - AD.start.y) * (BC.end.y - BC.start.y)
        assert abs(dot_product) < epsilon, (
            f"几何验证失败：AD与BC不垂直，点积 = {dot_product:.4f}"
        )

        print("✓ 几何验证通过")

    def run(self, ctx):
        """运行可视化"""
        self.calculate_geometry()
        self.assert_geometry()

        for scene in self.SCENES:
            self.play_scene(scene.num, scene.name, scene.duration, ctx)


# 扩展 Point 类以支持绘制
# 扩展 Point 类以支持绘制
def point_to_screen_coords(self, canvas):
    """Point 类的 to_screen_coords 方法"""
    screen_x = self.x * canvas.scale + canvas.origin_x
    screen_y = canvas.origin_y - self.y * canvas.scale
    return (screen_x, screen_y)

Point.to_screen_coords = point_to_screen_coords


# 模拟 Canvas 类
class MockCanvas:
    """模拟 Canvas 用于测试"""
    def __init__(self, width, height):
        self.width = width
        self.height = height
        self.canvas = type('', (), {
            'width': width,
            'height': height
        })()
        # Canvas 属性
        self.globalAlpha = 1.0
        self.strokeStyle = '#ffffff'
        self.lineWidth = 2
        self.fillStyle = '#000000'

    def clear_rect(self, x, y, w, h):
        pass

    def begin_path(self):
        pass

    def move_to(self, x, y):
        pass

    def line_to(self, x, y):
        pass

    def stroke(self):
        pass

    def save(self):
        pass

    def restore(self):
        pass

    def translate(self, x, y):
        pass

    def scale(self, sx, sy):
        pass


# 测试代码
if __name__ == '__main__':
    # 创建可视化实例
    viz = IsoscelesTriangleProof()

    # 创建模拟画布
    canvas = MockCanvas(800, 600)

    # 运行可视化
    print("开始数学可视化动画...")
    viz.run(canvas)
    print("动画完成")