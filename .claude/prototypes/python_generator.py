"""
Python 动画生成工具

从 math-viz 脚手架生成动画数据，输出为 JSON 供 HarmonyOS 播放器使用
"""

import json
from dataclasses import dataclass, asdict
from typing import Dict, List, Any
from enhanced_math_viz import (
    ManimStyleMathVisualization,
    Point, Line, Circle,
    SceneInfo, Animation,
    CreateAnimation, LineCreate, TransformAnimation, IndicateAnimation
)


@dataclass
class AnimationData:
    """动画数据结构"""
    type: str
    target: str  # 元素名称或ID
    duration: float
    params: Dict[str, Any]


@dataclass
class SceneData:
    """场景数据结构"""
    num: int
    name: str
    duration: float
    animations: List[AnimationData]
    elements: Dict[str, Any]  # 场景中可见的元素


@dataclass
class GeometryData:
    """几何数据结构"""
    points: Dict[str, Dict[str, float]]
    lines: Dict[str, Dict[str, str]]
    circles: Dict[str, Dict[str, Any]]


@dataclass
class AnimationMetadata:
    """动画元数据"""
    title: str
    version: str
    total_duration: float
    created_at: str
    scene_count: int


class AnimationGenerator:
    """
    动画生成器
    将 math-viz 可视化转换为动画数据
    """

    def __init__(self, visualization: ManimStyleMathVisualization):
        self.viz = visualization
        self.metadata = None
        self.geometry = None
        self.scenes = []

    def generate_metadata(self) -> AnimationMetadata:
        """生成元数据"""
        total_duration = sum(scene.duration for scene in self.viz.SCENES)

        self.metadata = AnimationMetadata(
            title="等腰三角形性质证明",
            version="1.0",
            total_duration=total_duration,
            created_at="2024-01-01",
            scene_count=len(self.viz.SCENES)
        )
        return self.metadata

    def serialize_geometry(self) -> GeometryData:
        """序列化几何数据"""
        geometry = self.viz.geometry

        # 序列化点
        points = {}
        for name, point in geometry['points'].items():
            points[name] = {'x': point.x, 'y': point.y}

        # 序列化线
        lines = {}
        for name, line in geometry['lines'].items():
            lines[name] = {
                'start': f"{line.start.x},{line.start.y}",
                'end': f"{line.end.x},{line.end.y}",
                'length': line.length
            }

        # 序列化圆
        circles = {}
        for name, circle in geometry['circles'].items():
            circles[name] = {
                'center': {'x': circle.center.x, 'y': circle.center.y},
                'radius': circle.radius
            }

        self.geometry = GeometryData(points, lines, circles)
        return self.geometry

    def generate_scene_data(self, scene: SceneInfo) -> SceneData:
        """生成单个场景数据"""
        scene_data = SceneData(
            num=scene.num,
            name=scene.name,
            duration=scene.duration,
            animations=[],
            elements={}
        )

        # 根据场景号生成动画
        if scene.num == 1:
            # 场景1：展示等腰三角形
            scene_data.animations = [
                AnimationData(
                    type="LineAnimation",
                    target="AB",
                    duration=1.0,
                    params={"color": "#00c6ff", "width": 2}
                ),
                AnimationData(
                    type="LineAnimation",
                    target="AC",
                    duration=1.0,
                    params={"color": "#00c6ff", "width": 2}
                ),
                AnimationData(
                    type="LineAnimation",
                    target="BC",
                    duration=1.0,
                    params={"color": "#00c6ff", "width": 2}
                )
            ]
            scene_data.elements = {
                "points": ["A", "B", "C"],
                "lines": ["AB", "AC", "BC"]
            }

        elif scene.num == 2:
            # 场景2：标记中点
            scene_data.animations = [
                AnimationData(
                    type="PointAnimation",
                    target="D",
                    duration=0.5,
                    params={"color": "#FFD700", "size": 8}
                ),
                AnimationData(
                    type="LineAnimation",
                    target="BD",
                    duration=1.0,
                    params={"color": "#666666", "width": 1, "dashed": True}
                ),
                AnimationData(
                    type="LineAnimation",
                    target="DC",
                    duration=1.0,
                    params={"color": "#666666", "width": 1, "dashed": True}
                )
            ]
            scene_data.elements = {
                "points": ["A", "B", "C", "D"],
                "lines": ["AB", "AC", "BC", "BD", "DC"]
            }

        elif scene.num == 3:
            # 场景3：高亮等腰
            scene_data.animations = [
                AnimationData(
                    type="PulseAnimation",
                    target="AB",
                    duration=2.0,
                    params={"color": "#ff006e", "scale": 1.2}
                ),
                AnimationData(
                    type="PulseAnimation",
                    target="AC",
                    duration=2.0,
                    params={"color": "#ff006e", "scale": 1.2}
                )
            ]
            scene_data.elements = {
                "points": ["A", "B", "C", "D"],
                "lines": ["AB", "AC", "BC", "AD"]
            }

        elif scene.num == 4:
            # 场景4：绘制中线
            scene_data.animations = [
                AnimationData(
                    type="LineAnimation",
                    target="AD",
                    duration=1.5,
                    params={"color": "#00ff00", "width": 3}
                )
            ]
            scene_data.elements = {
                "points": ["A", "B", "C", "D"],
                "lines": ["AB", "AC", "BC", "AD"]
            }

        elif scene.num == 5:
            # 场景5：证明垂直
            scene_data.animations = [
                AnimationData(
                    type="RightAngleAnimation",
                    target="B-D-C",
                    duration=1.0,
                    params={"color": "#00ff00", "size": 20}
                ),
                AnimationData(
                    type="PulseAnimation",
                    target="AD",
                    duration=2.0,
                    params={"color": "#00ff00", "scale": 1.2}
                )
            ]
            scene_data.elements = {
                "points": ["A", "B", "C", "D"],
                "lines": ["AB", "AC", "BC", "AD"]
            }

        return scene_data

    def generate_all_scenes(self) -> List[SceneData]:
        """生成所有场景数据"""
        for scene in self.viz.SCENES:
            scene_data = self.generate_scene_data(scene)
            self.scenes.append(scene_data)
        return self.scenes

    def export_to_json(self, filepath: str):
        """导出为 JSON 文件"""
        # 生成数据
        self.generate_metadata()
        self.serialize_geometry()
        self.generate_all_scenes()

        # 构建输出数据
        output_data = {
            "metadata": asdict(self.metadata),
            "geometry": {
                "points": self.geometry.points,
                "lines": self.geometry.lines,
                "circles": self.geometry.circles
            },
            "scenes": []
        }

        # 序列化场景
        for scene in self.scenes:
            scene_dict = asdict(scene)
            # 移除 dataclass 特殊字段
            scene_dict.pop('__dataclass_fields__', None)
            scene_dict.pop('__dataclass_params__', None)
            output_data["scenes"].append(scene_dict)

        # 写入文件
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(output_data, f, indent=2, ensure_ascii=False)

        print(f"动画数据已导出到: {filepath}")
        print(f"总时长: {self.metadata.total_duration}秒")
        print(f"场景数量: {self.metadata.scene_count}")

    def generate_typescript_interfaces(self, output_dir: str):
        """生成 TypeScript 接口定义"""
        interfaces = """
// 动画数据类型定义
export interface AnimationMetadata {
  title: string;
  version: string;
  total_duration: number;
  created_at: string;
  scene_count: number;
}

export interface PointData {
  x: number;
  y: number;
}

export interface LineData {
  start: string; // "x,y"
  end: string;   // "x,y"
  length: number;
}

export interface CircleData {
  center: PointData;
  radius: number;
}

export interface AnimationData {
  type: string;
  target: string;
  duration: number;
  params: Record<string, any>;
}

export interface SceneData {
  num: number;
  name: string;
  duration: number;
  animations: AnimationData[];
  elements: {
    points: string[];
    lines: string[];
    circles?: string[];
  };
}

export interface AnimationPackage {
  metadata: AnimationMetadata;
  geometry: {
    points: Record<string, PointData>;
    lines: Record<string, LineData>;
    circles: Record<string, CircleData>;
  };
  scenes: SceneData[];
}
"""

        with open(f"{output_dir}/animation_types.ts", "w", encoding="utf-8") as f:
            f.write(interfaces)

        print(f"TypeScript 类型定义已生成: {output_dir}/animation_types.ts")


def main():
    """主函数 - 生成动画数据"""
    # 创建可视化实例
    from enhanced_math_viz import IsoscelesTriangleProof
    viz = IsoscelesTriangleProof()

    # 先计算几何数据
    viz.calculate_geometry()

    # 创建生成器
    generator = AnimationGenerator(viz)

    # 输出目录
    import os
    output_dir = "./output"
    os.makedirs(output_dir, exist_ok=True)

    # 生成 JSON 数据
    json_path = os.path.join(output_dir, "triangle_proof_animation.json")
    generator.export_to_json(json_path)

    # 生成 TypeScript 接口
    generator.generate_typescript_interfaces(output_dir)

    # 生成播放器使用示例
    create_player_example(output_dir)


def create_player_example(output_dir: str):
    """创建播放器使用示例"""
    example = """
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
"""

    with open(f"{output_dir}/player_example.ts", "w", encoding="utf-8") as f:
        f.write(example)

    print(f"播放器示例已生成: {output_dir}/player_example.ts")


if __name__ == "__main__":
    main()