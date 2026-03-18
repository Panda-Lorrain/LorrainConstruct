"""
等腰三角形性质证明 - Manim 社区版实现

用于验证方案 C 的可行性：Python/Manim 生成视频，鸿蒙应用播放
"""

from manim import *
from dataclasses import dataclass
from typing import Dict, List


@dataclass
class Point:
    """二维点"""
    x: float
    y: float

    def to_manim_coords(self):
        """转换为 Manim 坐标（z=0）"""
        return [self.x, self.y, 0]


class IsoscelesTriangleProof(Scene):
    """
    等腰三角形性质证明 - Manim 实现

    已知：△ABC 中，AB = AC，D 是 BC 的中点。
    求证：AD ⊥ BC
    """

    def construct(self):
        # 场景1：展示等腰三角形
        self.scene1_show_triangle()

        # 场景2：标记中点
        self.scene2_mark_midpoint()

        # 场景3：高亮等腰
        self.scene3_highlight_equal()

        # 场景4：绘制中线
        self.scene4_draw_median()

        # 场景5：证明垂直
        self.scene5_prove_perpendicular()

    def scene1_show_triangle(self):
        """场景1：展示等腰三角形"""
        A = [0, 3, 0]  # 顶部点
        B = [-2, 0, 0]  # 左下点
        C = [2, 0, 0]   # 右下点

        # 创建三条边
        ab = Line(A, B, color=BLUE)
        ac = Line(A, C, color=BLUE)
        bc = Line(B, C, color=BLUE)

        # 逐条绘制
        self.play(Create(ab), Create(ac), Create(bc))
        self.wait(1)

        # 标注点
        a_dot = Dot(A, color=RED, radius=0.1)
        b_dot = Dot(B, color=RED, radius=0.1)
        c_dot = Dot(C, color=RED, radius=0.1)

        a_label = Text("A").next_to(a_dot, UP)
        b_label = Text("B").next_to(b_dot, DOWN)
        c_label = Text("C").next_to(c_dot, DOWN)

        self.play(Create(a_dot), Create(b_dot), Create(c_dot))
        self.play(Create(a_label), Create(b_label), Create(c_label))

        self.wait(2)

    def scene2_mark_midpoint(self):
        """场景2：标记中点"""
        B = [-2, 0, 0]
        C = [2, 0, 0]

        # D 是 BC 的中点
        D = [0, 0, 0]

        # 绘制点 D
        d_dot = Dot(D, color=YELLOW, radius=0.15)
        d_label = Text("D").next_to(d_dot, DOWN)

        self.play(Create(d_dot), Create(d_label))
        self.wait(0.5)

        # 绘制 BD 和 DC（虚线）
        bd = Line(B, D, color=GRAY, stroke_width=2)
        dc = Line(D, C, color=GRAY, stroke_width=2)

        bd.set_dashed(True, 0.3)
        dc.set_dashed(True, 0.3)

        self.play(Create(bd), Create(dc))
        self.wait(1)

        # 显示文字 BD = DC
        eq_text = Text("BD = DC", color=YELLOW).shift(DOWN * 1.5)
        self.play(Create(eq_text))
        self.wait(2)

    def scene3_highlight_equal(self):
        """场景3：高亮等腰"""
        B = [-2, 0, 0]
        C = [2, 0, 0]
        A = [0, 3, 0]

        # 高亮 AB 和 AC
        ab = Line(A, B, color=RED, stroke_width=6)
        ac = Line(A, C, color=RED, stroke_width=6)

        self.play(Transform(Line(A, B), ab))
        self.play(Transform(Line(A, C), ac))
        self.wait(0.5)

        # 显示文字 AB = AC
        eq_text = Text("AB = AC", color=RED).shift(UP * 1.5)
        self.play(Create(eq_text))
        self.wait(2)

    def scene4_draw_median(self):
        """场景4：绘制中线"""
        A = [0, 3, 0]
        D = [0, 0, 0]

        # 绘制 AD
        ad = Line(A, D, color=GREEN, stroke_width=4)
        self.play(Create(ad))
        self.wait(0.5)

        # 重新标注 D
        d_label = Text("D", color=GREEN).next_to(D + [0, 0.3, 0], DOWN)
        self.play(Create(d_label))
        self.wait(2)

    def scene5_prove_perpendicular(self):
        """场景5：证明垂直"""
        # 绘制直角符号
        D = [0, 0, 0]
        B = [-2, 0, 0]
        C = [2, 0, 0]

        # 创建直角符号
        right_angle = RightAngle(
            Line(D, B),
            Line(D, C),
            radius=0.3,
            color=GREEN
        )

        self.play(Create(right_angle))
        self.wait(0.5)

        # 高亮 AD
        A = [0, 3, 0]
        ad = Line(A, D, color=GREEN, stroke_width=6)
        self.play(Transform(Line(A, D), ad))
        self.wait(0.5)

        # 显示结论
        conclusion = Text("AD ⊥ BC", color=GREEN).shift(UP * 1.5)
        self.play(Create(conclusion))
        self.wait(2)


if __name__ == "__main__":
    # 配置 Manim 输出
    config.media_dir = "./media"
    config.output_file = "isosceles_triangle_proof.mp4"

    # 运行动画
    scene = IsoscelesTriangleProof()
    scene.render()