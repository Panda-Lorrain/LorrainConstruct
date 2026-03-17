# 几何图形编辑器 - 架构设计文档

## 一、项目概述

### 1.1 项目定位
面向中学生的几何图形解题辅助工具，通过拍照识别题目，提供交互式图形编辑环境。

### 1.2 核心价值
- AI 辅助识别题目中的图形
- 交互式图形编辑，便于理解题目
- 可视化解题步骤
- 支持拖拽、缩放等直观操作

---

## 二、整体架构设计

### 2.1 界面结构
```
┌─────────────────────────────────────────────────────┐
│              顶部工具栏                      │
├─────────────────────────────────────────────────────┤
│                                             │
│                                             │
│          画板区域（可缩放、拖拽）            │
│                                             │
│         - 网格层（背景）                   │
│         - 图形层（交互）                   │
│         - 选中层（反馈）                   │
│         - 辅助线层（标注）                 │
│                                             │
├─────────────────────────────────────────────────────┤
│          底部属性栏（可选）                 │
│  或侧边栏（图形列表、属性编辑）             │
└─────────────────────────────────────────────────────┘
```

### 2.2 组件层次
```
Index (主入口)
├── Toolbar (工具栏)
├── CanvasBoard (画板)
│   ├── GridLayer (网格层)
│   ├── ShapeLayer (图形层)
│   ├── SelectionLayer (选中层)
│   └── GuideLayer (辅助线层)
├── PropertyPanel (属性面板)
└── ShapeLibrary (图形库)
```

---

## 三、技术选型

### 3.1 画板实现方案

#### 方案对比

| 方案 | 优点 | 缺点 | 推荐度 |
|------|--------|--------|----------|
| Canvas | 性能好、适合复杂图形、支持硬件加速 | 坐标计算复杂 | ⭐⭐⭐⭐ |
| 声明式组件堆叠 | 代码直观、易于理解 | 性能差、大量图形时卡顿 | ⭐⭐ |
| SVG 渲染 | 矢量清晰、易于导出 | 复杂交互实现困难 | ⭐ |

#### 推荐方案：Canvas

**理由：**
- 几何图形编辑器需要处理大量图形元素
- 缩放、平移等操作需要高性能渲染
- Canvas 支持局部重绘，效率更高

### 3.2 状态管理方案

```
本地状态：使用 @State
- 当前工具
- 图形列表
- 选中状态
- 缩放平移参数

应用状态：使用 AppStorage
- 用户设置
- 全局配置
```

---

## 四、核心数据结构

### 4.1 图形基础接口
```typescript
interface Shape {
  id: string                    // 唯一标识
  type: ShapeType              // 图形类型
  visible: boolean             // 是否可见
  locked: boolean              // 是否锁定
  layer: number                // 所在图层
  created: number              // 创建时间戳
}

type ShapeType =
  | 'point'        // 点
  | 'line'         // 线段
  | 'ray'          // 射线
  | 'circle'       // 圆
  | 'arc'          // 弧
  | 'rectangle'    // 矩形
  | 'polygon'      // 多边形
  | 'text'         // 文字
  | 'angle'        // 角标记
```

### 4.2 具体图形定义
```typescript
// 点
interface PointShape extends Shape {
  type: 'point'
  x: number
  y: number
  label?: string            // 标签（如 A、B、C）
  radius?: number           // 显示半径
}

// 线段/射线
interface LineShape extends Shape {
  type: 'line' | 'ray'
  x1: number
  y1: number
  x2: number
  y2: number
  label?: string            // 端点标签
  showArrow?: boolean       // 是否显示箭头
}

// 圆
interface CircleShape extends Shape {
  type: 'circle'
  cx: number               // 圆心 X
  cy: number               // 圆心 Y
  radius: number            // 半径
  showCenter?: boolean     // 是否显示圆心
  showRadius?: boolean     // 是否显示半径标注
}

// 弧
interface ArcShape extends Shape {
  type: 'arc'
  cx: number
  cy: number
  radius: number
  startAngle: number       // 起始角度
  endAngle: number         // 结束角度
}

// 矩形
interface RectShape extends Shape {
  type: 'rectangle'
  x: number
  y: number
  width: number
  height: number
  rotation?: number         // 旋转角度
}

// 多边形
interface PolygonShape extends Shape {
  type: 'polygon'
  points: Array<{x: number, y: number}>
  closed: boolean           // 是否闭合
  label?: string            // 顶点标签
}

// 文字
interface TextShape extends Shape {
  type: 'text'
  content: string           // 文字内容
  x: number
  y: number
  fontSize?: number         // 字号
  fontFamily?: string      // 字体
}

// 角标记
interface AngleShape extends Shape {
  type: 'angle'
  vertex: {x: number, y: number}     // 顶点
  side1: {x: number, y: number}     // 边1 方向点
  side2: {x: number, y: number}     // 边2 方向点
  radius?: number                        // 标记半径
}
```

### 4.3 辅助线/标注
```typescript
interface Annotation {
  id: string
  type: 'measure' | 'label' | 'angle'
  content: string
  position: {x: number, y: number}
  targetShapeId?: string    // 关联的图形ID
}
```

---

## 五、状态管理设计

### 5.1 画板状态
```typescript
@Component
struct CanvasBoard {
  // 变换状态
  @State scale: number = 1.0           // 缩放比例
  @State offsetX: number = 0            // X 轴平移（像素）
  @State offsetY: number = 0            // Y 轴平移（像素）

  // 交互状态
  @State isDragging: boolean = false    // 是否正在拖拽
  @State draggedShape: string = ''     // 当前拖拽的图形ID
  @State selectedShapes: string[] = []  // 选中的图形ID列表

  // 工具状态
  @State currentTool: ToolType = 'select'
  @State showGrid: boolean = true
  @State gridSize: number = 20
  @State showAxis: boolean = true   // 是否显示坐标轴

  // 图形数据
  @State shapes: Shape[] = []
  @State annotations: Annotation[] = []
}
```

### 5.2 工具类型
```typescript
type ToolType =
  | 'select'      // 选择工具
  | 'point'       // 画点工具
  | 'line'        // 画线工具
  | 'ray'         // 画射线工具
  | 'circle'      // 画圆工具
  | 'arc'         // 画弧工具
  | 'rectangle'   // 画矩形工具
  | 'polygon'     // 画多边形工具
  | 'text'        // 文字工具
  | 'label'       // 标签工具
  | 'measure'     // 测量工具（距离、角度）
```

---

## 六、交互设计

### 6.1 触摸事件处理
```typescript
// 单指点击 - 选择图形/开始绘制
onTouch(event: TouchEvent) {
  if (currentTool === 'select') {
    hitTestSelection(event.x, event.y)
  } else if (isDrawing) {
    continueDrawing(event.x, event.y)
  }
}

// 单指拖拽 - 移动图形/平移画板
onPan(event: PanGestureEvent) {
  if (selectedShape && isDragging) {
    moveSelectedShape(event.offsetX, event.offsetY)
  } else if (currentTool === 'select') {
    // 拖拽平移画板
    this.offsetX += event.offsetX / this.scale
    this.offsetY += event.offsetY / this.scale
  }
}

// 双指捏合 - 缩放画板
onPinch(event: PinchGestureEvent) {
  const newScale = this.scale * event.scale
  // 限制缩放范围
  this.scale = clamp(newScale, 0.1, 10)
}

// 双指拖拽 - 同时缩放和平移
onTwoFingerPan(event: PanGestureEvent) {
  this.offsetX += event.offsetX / this.scale
  this.offsetY += event.offsetY / this.scale
}
```

### 6.2 图形操作
```typescript
// 拖拽移动图形
moveShape(shapeId: string, dx: number, dy: number) {
  const shape = findShape(shapeId)
  if (shape) {
    shape.x += dx
    shape.y += dy
    // 对于多边形，所有顶点都移动
    if (shape.type === 'polygon') {
      shape.points.forEach(p => {
        p.x += dx
        p.y += dy
      })
    }
  }
}

// 调整图形大小（通过控制点）
resizeShape(shapeId: string, handleType: string, dx: number, dy: number) {
  // 根据不同图形类型处理调整逻辑
}

// 旋转图形
rotateShape(shapeId: string, angle: number) {
  const shape = findShape(shapeId)
  // 计算旋转后的坐标
}
```

---

## 七、渲染算法

### 7.1 坐标转换
```typescript
// 画板坐标 -> 屏幕坐标
toScreenCoords(shapeX: number, shapeY: number): {x: number, y: number} {
  const centerX = this.canvasWidth / 2
  const centerY = this.canvasHeight / 2
  return {
    x: (shapeX - this.offsetX) * this.scale + centerX,
    y: (shapeY - this.offsetY) * this.scale + centerY
  }
}

// 屏幕坐标 -> 画板坐标
toCanvasCoords(screenX: number, screenY: number): {x: number, y: number} {
  const centerX = this.canvasWidth / 2
  const centerY = this.canvasHeight / 2
  return {
    x: (screenX - centerX) / this.scale + this.offsetX,
    y: (screenY - centerY) / this.scale + this.offsetY
  }
}
```

### 7.2 碰撞检测
```typescript
// 点碰撞检测（用于选择）
hitTestPoint(shape: PointShape, x: number, y: number): boolean {
  const dist = Math.sqrt((x - shape.x)**2 + (y - shape.y)**2)
  return dist <= shape.radius || 10
}

// 线段碰撞检测
hitTestLine(shape: LineShape, x: number, y: number): boolean {
  // 计算点到线段的距离
  return pointToLineDistance(x, y, shape.x1, shape.y1, shape.x2, shape.y2) < threshold
}

// 圆碰撞检测
hitTestCircle(shape: CircleShape, x: number, y: number): boolean {
  const dist = Math.sqrt((x - shape.cx)**2 + (y - shape.cy)**2)
  return dist <= shape.radius
}
```

### 7.3 网格绘制
```typescript
drawGrid(canvas: Canvas) {
  const step = this.gridSize * this.scale
  const startX = this.offsetX % step
  const startY = this.offsetY % step

  // 绘制纵向网格线
  for (let x = startX; x < this.canvasWidth; x += step) {
    canvas.beginPath()
    canvas.moveTo(x, 0)
    canvas.lineTo(x, this.canvasHeight)
    canvas.stroke()
  }

  // 绘制横向网格线
  for (let y = startY; y < this.canvasHeight; y += step) {
    canvas.beginPath()
    canvas.moveTo(0, y)
    canvas.lineTo(this.canvasWidth, y)
    canvas.stroke()
  }

  // 绘制坐标轴
  drawCoordinateAxes(canvas)
}
```

---

## 八、功能模块划分

### 8.1 文件结构
```
entry/src/main/ets/
├── pages/
│   ├── Index.ets              # 主页面（当前聊天界面）
│   ├── Editor.ets            # 图形编辑器主页面
│   └── Profile.ets           # 个人中心
├── components/
│   ├── Toolbar.ets            # 工具栏组件
│   ├── CanvasBoard.ets         # 画板组件
│   ├── ShapeRenderer.ets       # 图形渲染组件
│   ├── GridLayer.ets           # 网格层
│   ├── PropertyPanel.ets       # 属性面板
│   └── ToolButton.ets         # 工具按钮组件
├── models/
│   ├── Shape.ets               # 图形数据模型
│   ├── Geometry.ets            # 几何计算工具
│   └── Coordinate.ets          # 坐标转换工具
└── utils/
    ├── HitTest.ets             # 碰撞检测工具
    └── CanvasHelper.ets         # Canvas 辅助函数
```

### 8.2 模块职责

| 模块 | 职责 |
|------|--------|
| Toolbar | 提供各种绘图工具的入口按钮 |
| CanvasBoard | 管理画板状态、处理缩放平移、协调各层渲染 |
| ShapeRenderer | 负责图形的绘制和渲染 |
| GridLayer | 绘制网格、坐标轴等辅助元素 |
| PropertyPanel | 显示和编辑选中图形的属性 |
| Geometry | 提供几何计算方法（距离、角度、交点等） |
| Coordinate | 提供坐标转换方法（屏幕<->画板） |
| HitTest | 提供碰撞检测和点选算法 |

---

## 九、扩展性设计

### 9.1 AI 识别接口
```typescript
interface AIRecognitionService {
  // 图形识别
  recognizeShapes(imagePath: string): Promise<Shape[]>

  // 文字识别
  recognizeText(imagePath: string): Promise<string>

  // 解题建议
  getSolutionHint(question: string, shapes: Shape[]): Promise<string>
}

// 实现
class DeepSeekRecognitionService implements AIRecognitionService {
  async recognizeShapes(imagePath: string): Promise<Shape[]> {
    // 调用 AI API 识别图形
    // 返回结构化的图形数据
  }
}
```

### 9.2 数据存储
```typescript
interface StorageService {
  saveDrawing(drawing: Drawing): Promise<void>
  loadDrawing(id: string): Promise<Drawing>
  saveTemplate(shape: Shape): Promise<void>
  loadTemplates(): Promise<Shape[]>
}

interface Drawing {
  id: string
  name: string
  thumbnail: string
  shapes: Shape[]
  annotations: Annotation[]
  createdAt: number
}
```

---

## 十、实现优先级

### Phase 1：基础画板
- [ ] Canvas 画板基础框架
- [ ] 网格绘制
- [ ] 坐标轴显示
- [ ] 基本缩放和平移

### Phase 2：工具系统
- [ ] 选择工具和碰撞检测
- [ ] 点工具
- [ ] 线段工具
- [ ] 圆形工具
- [ ] 矩形工具
- [ ] 多边形工具

### Phase 3：交互功能
- [ ] 图形拖拽
- [ ] 图形调整大小
- [ ] 图形旋转
- [ ] 删除功能
- [ ] 撤销重做

### Phase 4：高级功能
- [ ] 标注和标签
- [ ] 辅助线绘制
- [ ] 测量工具（距离、角度）
- [ ] 图形约束（垂直、平行、相切等）

### Phase 5：AI 集成
- [ ] 图像上传界面
- [ ] AI 识别接口
- [ ] 识别结果导入画板
- [ ] AI 解题辅助

### Phase 6：数据管理
- [ ] 保存/加载绘图
- [ ] 模板库
- [ ] 历史记录
- [ ] 导出功能（图片、PDF）

---

## 十一、技术栈总结

| 层级 | 技术 |
|------|------|
| UI 框架 | ArkUI (HarmonyOS 原生) |
| 渲染方式 | Canvas 2D |
| 状态管理 | @State + AppStorage |
| 网络请求 | HTTP / AI SDK |
| 数据存储 | Preferences / 文件存储 |
| 图像处理 | ImagePacker |
| 数学计算 | 自定义几何库 |

---

## 十二、注意事项

### 12.1 性能优化
- 图形数量超过 100 时考虑使用虚拟列表
- Canvas 重绘采用脏矩形技术
- 避免频繁的内存分配

### 12.2 用户体验
- 提供撤销/重做（最少 20 步）
- 提供键盘快捷键支持
- 长按图形显示上下文菜单

### 12.3 兼容性
- 支持不同屏幕尺寸
- 支持深色模式
- 支持横竖屏切换
