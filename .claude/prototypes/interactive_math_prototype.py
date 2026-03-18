"""
交互式数学模型原型

AI生成可交互的几何模型，HarmonyOS 实时渲染和交互
无需复杂动画，支持直接操控图形
"""

import json
import math
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple
from enum import Enum


class ConstraintType(Enum):
    """约束类型"""
    LENGTH_EQUAL = "length_equal"  # 长度相等
    PERPENDICULAR = "perpendicular"  # 垂直
    PARALLEL = "parallel"  # 平行
    RATIO = "ratio"  # 比例
    FIXED_POINT = "fixed_point"  # 固定点


@dataclass
class InteractivePoint:
    """交互式点"""
    id: str
    x: float
    y: float
    draggable: bool = True
    label: str = ""
    color: str = "#ffffff"
    description: str = ""

    def distance_to(self, other: 'InteractivePoint') -> float:
        """计算到另一点的距离"""
        return math.sqrt((self.x - other.x)**2 + (self.y - other.y)**2)

    def to_screen_coords(self, origin_x: float, origin_y: float, scale: float) -> Tuple[float, float]:
        """转换为屏幕坐标"""
        screen_x = origin_x + self.x * scale
        screen_y = origin_y - self.y * scale
        return (screen_x, screen_y)

    def from_screen_coords(self, screen_x: float, screen_y: float, origin_x: float, origin_y: float, scale: float):
        """从屏幕坐标更新"""
        self.x = (screen_x - origin_x) / scale
        self.y = (origin_y - screen_y) / scale


@dataclass
class InteractiveLine:
    """交互式线段"""
    id: str
    start: str  # point id
    end: str    # point id
    color: str = "#00c6ff"
    width: float = 2.0
    description: str = ""

    def get_length(self, points: Dict[str, InteractivePoint]) -> float:
        """获取长度"""
        if self.start in points and self.end in points:
            return points[self.start].distance_to(points[self.end])
        return 0.0

    def get_direction(self, points: Dict[str, InteractivePoint]) -> Tuple[float, float]:
        """获取方向向量"""
        if self.start in points and self.end in points:
            p1 = points[self.start]
            p2 = points[self.end]
            dx = p2.x - p1.x
            dy = p2.y - p1.y
            length = math.sqrt(dx*dx + dy*dy)
            if length > 0:
                return (dx/length, dy/length)
        return (0, 0)


@dataclass
class Constraint:
    """约束条件"""
    type: ConstraintType
    elements: List[str]  # 约束涉及的元素ID
    message: str = ""
    tolerance: float = 1e-4

    def apply(self, points: Dict[str, InteractivePoint], lines: Dict[str, InteractiveLine]) -> bool:
        """应用约束，返回是否需要调整"""
        if self.type == ConstraintType.LENGTH_EQUAL:
            return self._apply_length_equal(points, lines)
        elif self.type == ConstraintType.PERPENDICULAR:
            return self._apply_perpendicular(points, lines)
        return False

    def _apply_length_equal(self, points: Dict[str, InteractivePoint], lines: Dict[str, InteractiveLine]) -> bool:
        """应用长度相等约束"""
        if len(self.elements) < 2:
            return False

        # 获取第一条线段作为参考
        ref_line = self.find_line_by_id(self.elements[0], lines, points)
        if not ref_line:
            return False

        ref_length = ref_line.get_length(points)

        # 调整其他线段
        adjusted = False
        for line_id in self.elements[1:]:
            line = self.find_line_by_id(line_id, lines, points)
            if line:
                current_length = line.get_length(points)
                if abs(current_length - ref_length) > self.tolerance:
                    # 调整端点位置
                    self._adjust_line_length(line, ref_length, points)
                    adjusted = True

        return adjusted

    def _apply_perpendicular(self, points: Dict[str, InteractivePoint], lines: Dict[str, InteractiveLine]) -> bool:
        """应用垂直约束"""
        if len(self.elements) < 2:
            return False

        line1 = self.find_line_by_id(self.elements[0], lines, points)
        line2 = self.find_line_by_id(self.elements[1], lines, points)

        if not line1 or not line2:
            return False

        # 检查是否垂直
        dir1 = line1.get_direction(points)
        dir2 = line2.get_direction(points)

        dot_product = dir1[0] * dir2[0] + dir1[1] * dir2[1]
        if abs(dot_product) > self.tolerance:
            # 调整第二个线段的方向
            self._adjust_line_perpendicular(line2, line1, points)
            return True

        return False

    def find_line_by_id(self, line_id: str, lines: Dict[str, InteractiveLine], points: Dict[str, InteractivePoint]) -> Optional[InteractiveLine]:
        """根据ID查找线段"""
        if line_id in lines:
            return lines[line_id]

        # 尝试通过点组合查找
        for line in lines.values():
            if line.start in points and line.end in points:
                # 检查是否匹配
                line_points = [line.start, line.end]
                if line_id in line_points and len(line_points) == 2:
                    # 根据另一个点的ID推断
                    other_point = line_points[0] if line_points[1] == line_id else line_points[1]
                    # 这里需要更复杂的逻辑，先返回None
                    pass

        return None

    def _adjust_line_length(self, line: InteractiveLine, target_length: float, points: Dict[str, InteractivePoint]):
        """调整线段长度"""
        if line.start not in points or line.end not in points:
            return

        p1 = points[line.start]
        p2 = points[line.end]

        current_length = p1.distance_to(p2)
        if current_length < 1e-6:
            return

        # 计算缩放比例
        scale = target_length / current_length

        # 保持p1不动，移动p2
        dx = (p2.x - p1.x) * scale
        dy = (p2.y - p1.y) * scale

        p2.x = p1.x + dx
        p2.y = p1.y + dy

    def _adjust_line_perpendicular(self, line1: InteractiveLine, line2: InteractiveLine, points: Dict[str, InteractivePoint]):
        """调整线段使其垂直"""
        if line1.start not in points or line1.end not in points:
            return

        if line2.start not in points or line2.end not in points:
            return

        p1 = points[line1.start]
        p2 = points[line1.end]

        # 计算line1的方向向量
        dx = p2.x - p1.x
        dy = p2.y - p1.y
        length = math.sqrt(dx*dx + dy*dy)

        if length < 1e-6:
            return

        # line1的单位法向量（垂直）
        nx = -dy / length
        ny = dx / length

        # 移动line2的端点
        p3 = points[line2.start]
        p4 = points[line2.end]

        # 将线段旋转到垂直方向
        # 简单实现：将线段旋转90度
        center_x = (p3.x + p4.x) / 2
        center_y = (p3.y + p4.y) / 2

        # 旋转90度
        angle = math.pi / 2
        cos_a = math.cos(angle)
        sin_a = math.sin(angle)

        # 旋转p3
        dx3 = p3.x - center_x
        dy3 = p3.y - center_y
        p3.x = center_x + dx3 * cos_a - dy3 * sin_a
        p3.y = center_y + dx3 * sin_a + dy3 * cos_a

        # 旋转p4
        dx4 = p4.x - center_x
        dy4 = p4.y - center_y
        p4.x = center_x + dx4 * cos_a - dy4 * sin_a
        p4.y = center_y + dx4 * sin_a + dy4 * cos_a


class InteractiveMathModel:
    """交互式数学模型"""

    def __init__(self):
        self.points: Dict[str, InteractivePoint] = {}
        self.lines: Dict[str, InteractiveLine] = {}
        self.constraints: List[Constraint] = []
        self.description = ""

    def add_point(self, point: InteractivePoint):
        """添加点"""
        self.points[point.id] = point

    def add_line(self, line: InteractiveLine):
        """添加线段"""
        self.lines[line.id] = line

    def add_constraint(self, constraint: Constraint):
        """添加约束"""
        self.constraints.append(constraint)

    def apply_constraints(self) -> int:
        """应用所有约束，返回调整的次数"""
        adjustments = 0
        max_iterations = 10

        for _ in range(max_iterations):
            made_adjustment = False

            for constraint in self.constraints:
                if constraint.apply(self.points, self.lines):
                    made_adjustment = True
                    adjustments += 1

            if not made_adjustment:
                break

        return adjustments

    def find_line_by_points(self, start_id: str, end_id: str) -> Optional[InteractiveLine]:
        """根据两个点找线段"""
        for line in self.lines.values():
            if (line.start == start_id and line.end == end_id) or \
               (line.start == end_id and line.end == start_id):
                return line
        return None

    def to_json(self) -> dict:
        """导出为JSON"""
        return {
            "description": self.description,
            "points": {
                pid: {
                    "x": p.x,
                    "y": p.y,
                    "draggable": p.draggable,
                    "label": p.label,
                    "color": p.color,
                    "description": p.description
                } for pid, p in self.points.items()
            },
            "lines": [
                {
                    "id": line.id,
                    "start": line.start,
                    "end": line.end,
                    "color": line.color,
                    "width": line.width,
                    "description": line.description
                } for line in self.lines.values()
            ],
            "constraints": [
                {
                    "type": constraint.type.value,
                    "elements": constraint.elements,
                    "message": constraint.message,
                    "tolerance": constraint.tolerance
                } for constraint in self.constraints
            ]
        }

    @classmethod
    def from_json(cls, data: dict) -> 'InteractiveMathModel':
        """从JSON加载"""
        model = cls()
        model.description = data.get("description", "")

        # 加载点
        for pid, p_data in data.get("points", {}).items():
            point = InteractivePoint(
                id=pid,
                x=p_data["x"],
                y=p_data["y"],
                draggable=p_data.get("draggable", True),
                label=p_data.get("label", pid),
                color=p_data.get("color", "#ffffff"),
                description=p_data.get("description", "")
            )
            model.add_point(point)

        # 加载线
        for l_data in data.get("lines", []):
            line = InteractiveLine(
                id=l_data["id"],
                start=l_data["start"],
                end=l_data["end"],
                color=l_data.get("color", "#00c6ff"),
                width=l_data.get("width", 2.0),
                description=l_data.get("description", "")
            )
            model.add_line(line)

        # 加载约束
        for c_data in data.get("constraints", []):
            constraint = Constraint(
                type=ConstraintType(c_data["type"]),
                elements=c_data["elements"],
                message=c_data.get("message", ""),
                tolerance=c_data.get("tolerance", 1e-4)
            )
            model.add_constraint(constraint)

        return model


class AIModelGenerator:
    """AI模型生成器"""

    def __init__(self):
        self.templates = {
            "等腰三角形": self._generate_isosceles_triangle,
            "直角三角形": self._generate_right_triangle,
            "平行四边形": self._generate_parallelogram,
        }

    def generate_model(self, problem_type: str, params: dict = None) -> InteractiveMathModel:
        """根据问题类型生成模型"""
        params = params or {}

        if problem_type in self.templates:
            return self.templates[problem_type](params)
        else:
            # 通用生成
            return self._generate_generic_model(params)

    def _generate_isosceles_triangle(self, params: dict) -> InteractiveMathModel:
        """生成等腰三角形模型"""
        model = InteractiveMathModel()
        model.description = "等腰三角形性质探索"

        # 创建点
        A = InteractivePoint("A", 0, 3, draggable=True, label="A", description="顶点")
        B = InteractivePoint("B", -2, 0, draggable=False, label="B", description="左底点")
        C = InteractivePoint("C", 2, 0, draggable=False, label="C", description="右底点")

        model.add_point(A)
        model.add_point(B)
        model.add_point(C)

        # 创建线
        AB = InteractiveLine("AB", "A", "B", description="腰AB")
        AC = InteractiveLine("AC", "A", "C", description="腰AC")
        BC = InteractiveLine("BC", "B", "C", description="底边BC")

        model.add_line(AB)
        model.add_line(AC)
        model.add_line(BC)

        # 添加约束
        model.add_constraint(Constraint(
            type=ConstraintType.LENGTH_EQUAL,
            elements=["AB", "AC"],
            message="AB = AC（等腰三角形）",
            tolerance=0.1
        ))

        return model

    def _generate_right_triangle(self, params: dict) -> InteractiveMathModel:
        """生成直角三角形模型"""
        model = InteractiveMathModel()
        model.description = "直角三角形性质探索"

        # 创建点
        A = InteractivePoint("A", 0, 3, draggable=True, label="A", description="直角点")
        B = InteractivePoint("B", -2, 0, draggable=False, label="B", description="点B")
        C = InteractivePoint("C", 2, 0, draggable=False, label="C", description="点C")

        model.add_point(A)
        model.add_point(B)
        model.add_point(C)

        # 创建线
        AB = InteractiveLine("AB", "A", "B", description="边AB")
        AC = InteractiveLine("AC", "A", "C", description="边AC")
        BC = InteractiveLine("BC", "B", "C", description="斜边BC")

        model.add_line(AB)
        model.add_line(AC)
        model.add_line(BC)

        # 添加垂直约束
        model.add_constraint(Constraint(
            type=ConstraintType.PERPENDICULAR,
            elements=["AB", "AC"],
            message="AB ⊥ AC（直角）",
            tolerance=0.1
        ))

        return model

    def _generate_parallelogram(self, params: dict) -> InteractiveMathModel:
        """生成平行四边形模型"""
        model = InteractiveMathModel()
        model.description = "平行四边形性质探索"

        # 创建点
        A = InteractivePoint("A", -2, 2, draggable=True, label="A", description="点A")
        B = InteractivePoint("B", 2, 2, draggable=True, label="B", description="点B")
        C = InteractivePoint("C", 3, -1, draggable=True, label="C", description="点C")
        D = InteractivePoint("D", -1, -1, draggable=True, label="D", description="点D")

        model.add_point(A)
        model.add_point(B)
        model.add_point(C)
        model.add_point(D)

        # 创建线
        AB = InteractiveLine("AB", "A", "B", description="边AB")
        BC = InteractiveLine("BC", "B", "C", description="边BC")
        CD = InteractiveLine("CD", "C", "D", description="边CD")
        DA = InteractiveLine("DA", "D", "A", description="边DA")
        AC = InteractiveLine("AC", "A", "C", description="对角线AC")
        BD = InteractiveLine("BD", "B", "D", description="对角线BD")

        model.add_line(AB)
        model.add_line(BC)
        model.add_line(CD)
        model.add_line(DA)
        model.add_line(AC)
        model.add_line(BD)

        # 添加平行约束
        model.add_constraint(Constraint(
            type=ConstraintType.PARALLEL,
            elements=["AB", "CD"],
            message="AB ∥ CD",
            tolerance=0.1
        ))

        model.add_constraint(Constraint(
            type=ConstraintType.PARALLEL,
            elements=["AD", "BC"],
            message="AD ∥ BC",
            tolerance=0.1
        ))

        return model

    def _generate_generic_model(self, params: dict) -> InteractiveMathModel:
        """生成通用模型"""
        model = InteractiveMathModel()
        model.description = "通用几何模型"

        # 默认创建一个三角形
        A = InteractivePoint("A", 0, 2, draggable=True, label="A")
        B = InteractivePoint("B", -1, 0, draggable=True, label="B")
        C = InteractivePoint("C", 1, 0, draggable=True, label="C")

        model.add_point(A)
        model.add_point(B)
        model.add_point(C)

        AB = InteractiveLine("AB", "A", "B")
        AC = InteractiveLine("AC", "A", "C")
        BC = InteractiveLine("BC", "B", "C")

        model.add_line(AB)
        model.add_line(AC)
        model.add_line(BC)

        return model


# 测试代码
def main():
    """测试生成器"""
    generator = AIModelGenerator()

    # 生成等腰三角形模型
    print("生成等腰三角形模型...")
    model = generator.generate_model("等腰三角形")

    # 应用约束
    adjustments = model.apply_constraints()
    print(f"约束调整次数: {adjustments}")

    # 导出JSON
    json_data = model.to_json()

    # 保存到文件
    with open("interactive_triangle_model.json", "w", encoding="utf-8") as f:
        json.dump(json_data, f, indent=2, ensure_ascii=False)

    print("模型已保存到 interactive_triangle_model.json")

    # 打印模型信息
    print(f"\n模型信息:")
    print(f"描述: {model.description}")
    print(f"点数量: {len(model.points)}")
    print(f"线段数量: {len(model.lines)}")
    print(f"约束数量: {len(model.constraints)}")

    # 测试交互
    print(f"\n测试交互:")
    point_a = model.points["A"]
    print(f"点A初始位置: ({point_a.x}, {point_a.y})")

    # 模拟拖拽
    point_a.x = 1.5
    point_a.y = 2.5

    # 重新应用约束
    adjustments = model.apply_constraints()
    print(f"拖拽后约束调整次数: {adjustments}")
    print(f"点A新位置: ({point_a.x}, {point_a.y})")


if __name__ == "__main__":
    main()