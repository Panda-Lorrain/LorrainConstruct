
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
