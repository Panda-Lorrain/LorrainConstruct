# 几何图形编辑器 - 架构设计文档

## 一、项目概述

### 1.1 项目定位
面向中学生的几何图形解题辅助工具，通过拍照识别题目，提供交互式图形编辑环境。

### 1.2 核心功能
- 聊天对话：与 AI 助手进行题目问答
- 图形编辑：交互式几何图形绘制和编辑
- 拍照识别：上传题目图片，AI 识别并生成图形
- 视图操作：缩放、平移、重置等画板操作

---

## 二、目录结构设计

```
LorrainConstruct/
├── AppScope/                           # 应用级配置和资源
│   └── resources/
│       └── base/
│           ├── element/                 # 颜色、字符串等资源
│           └── media/                   # 媒体资源
│
├── entry/                               # 应用主模块
│   ├── src/
│   │   └── main/
│   │       ├── ets/
│   │       │   ├── entryability/        # 应用入口
│   │       │   │   └── EntryAbility.ets
│   │       │   │
│   │       │   ├── pages/               # 页面层
│   │       │   │   ├── Index.ets         # 主页面（聊天对话）
│   │       │   │   ├── Editor.ets       # 几何图形编辑器
│   │       │   │   └── Profile.ets       # 个人中心
│   │       │   │
│   │       │   ├── components/          # 公共组件层
│   │       │   │   ├── chat/            # 聊天相关组件
│   │       │   │   │   ├── ChatMessage.ets       # 消息气泡
│   │       │   │   │   ├── ChatInput.ets         # 输入框组件
│   │       │   │   │   └── MessageList.ets        # 消息列表
│   │       │   │   │
│   │       │   │   ├── editor/          # 编辑器相关组件
│   │       │   │   │   ├── Toolbar.ets           # 工具栏
│   │       │   │   │   ├── ControlPanel.ets      # 控制面板
│   │       │   │   │   └── SideBar.ets           # 侧边栏
│   │       │   │   │
│   │       │   │   └── common/          # 通用组件
│   │       │   │       └── LoadingIndicator.ets  # 加载指示器
│   │       │   │
│   │       │   ├── models/              # 数据模型层
│   │       │   │   ├── ChatMessage.ets  # 聊天消息模型
│   │       │   │   ├── Geometry.ets      # 几何图形模型
│   │       │   │   └── EditorState.ets  # 编辑器状态模型
│   │       │   │
│   │       │   ├── services/            # 服务层
│   │       │   │   ├── ChatService.ets   # 聊天服务
│   │       │   │   ├── RecognitionService.ets  # 图像识别服务
│   │       │   │   └── StorageService.ets      # 数据存储服务
│   │       │   │
│   │       │   ├── utils/               # 工具类层
│   │       │   │   ├── Coordinate.ets    # 坐标转换工具
│   │       │   │   ├── CanvasHelper.ets  # Canvas 辅助函数
│   │       │   │   └── GeometryMath.ets  # 几何计算工具
│   │       │   │
│   │       │   ├── constants/           # 常量定义
│   │       │   │   ├── AppConstants.ets  # 应用常量
│   │       │   │   └── ColorConstants.ets # 颜色常量
│   │       │   │
│   │       │   └── types/               # 类型定义
│   │       │       └── index.ets        # 统一导出类型
│   │       │
│   │       └── resources/               # 资源文件
│   │           └── base/
│   │               ├── element/         # 颜色、字符串、浮点数
│   │               ├── media/           # 图片、图标
│   │               └── profile/         # 配置文件
│   │
│   └── build/                          # 构建产物
│
├── oh_modules/                         # 依赖模块
├── build-profile.json5                 # 构建配置
├── hvigorfile.ts                       # Hvigor 构建脚本
└── ARCHITECTURE.md                     # 本文档
```

---

## 三、技术选型

### 3.1 开发框架
| 技术 | 说明 | 理由 |
|------|------|------|
| HarmonyOS API 12 | 操作系统版本 | 提供最新特性和性能优化 |
| ArkTS | 编程语言 | TypeScript 超集，类型安全 |
| ArkUI | UI 框架 | 声明式 UI，高性能渲染 |
| Canvas 2D | 图形渲染 | 适合复杂图形编辑场景 |

### 3.2 状态管理
```typescript
// 局部状态：@State
// - 画布缩放、平移
// - 当前选中的工具
// - 图形列表

// 全局状态：@StorageLink / AppStorage
// - 用户信息
// - 主题设置
// - 配置参数
```

### 3.3 路由管理
```typescript
// 使用 @ohos.router
import router from '@ohos.router'

// 路由配置（main_pages.json）
{
  "src": [
    "pages/Index",      // 首页
    "pages/Editor",     // 编辑器
    "pages/Profile"     // 个人中心
  ]
}
```

---

## 四、核心模块设计

### 4.1 页面层 (Pages)

#### Index.ets - 主页面
**职责：**
- 聊天对话界面
- 消息列表展示
- 输入框和消息发送
- 侧边栏导航

**状态：**
```typescript
@State pageTitle: string = ''
@State inputText: string = ''
@State chatMessages: ChatMessage[] = []
@State isDrawerOpen: boolean = false
```

#### Editor.ets - 图形编辑器
**职责：**
- Canvas 画板渲染
- 几何图形绘制
- 视图缩放和平移
- 工具栏和控制面板

**状态：**
```typescript
// 变换状态
@State zoomScale: number = 1.0
@State offsetX: number = 0
@State offsetY: number = 0

// 工具状态
@State showGrid: boolean = true
@State currentTool: ToolType = 'select'
@State shapes: Shape[] = []
```

#### Profile.ets - 个人中心
**职责：**
- 用户信息展示
- 设置选项
- 历史记录查看

### 4.2 组件层 (Components)

#### 聊天组件
```
ChatMessage      - 单条消息气泡
ChatInput        - 输入框（含发送按钮）
MessageList      - 消息列表容器
```

#### 编辑器组件
```
Toolbar          - 顶部工具栏
ControlPanel     - 底部控制面板
ToolButton       - 工具按钮（带选中状态）
ShapeRenderer    - 图形渲染器
```

### 4.3 数据模型层 (Models)

#### 几何图形模型
```typescript
// 图形类型枚举
type ShapeType = 'point' | 'line' | 'circle' | 'rectangle' | 'polygon'

// 基础图形接口
interface Shape {
  id: string
  type: ShapeType
  visible: boolean
  selected: boolean
}

// 具体图形类型
interface PointShape extends Shape {
  type: 'point'
  x: number
  y: number
  label?: string
}

interface LineShape extends Shape {
  type: 'line'
  x1: number
  y1: number
  x2: number
  y2: number
}

interface CircleShape extends Shape {
  type: 'circle'
  cx: number
  cy: number
  radius: number
}
```

#### 聊天消息模型
```typescript
interface ChatMessage {
  id: number
  content: string
  isUser: boolean
  timestamp: number
  imageUrl?: string      // 可选的图片
  shapes?: Shape[]       // 可选的图形数据
}
```

### 4.4 服务层 (Services)

#### ChatService - 聊天服务
```typescript
class ChatService {
  async sendMessage(message: string): Promise<ChatMessage>
  async recognizeImage(image: PixelMap): Promise<Shape[]>
  async getSolution(question: string): Promise<string>
}
```

#### StorageService - 存储服务
```typescript
class StorageService {
  saveChatHistory(messages: ChatMessage[]): Promise<void>
  loadChatHistory(): Promise<ChatMessage[]>
  saveDrawing(id: string, shapes: Shape[]): Promise<void>
  loadDrawing(id: string): Promise<Shape[]>
}
```

### 4.5 工具类层 (Utils)

#### Coordinate - 坐标转换
```typescript
class Coordinate {
  toScreen(canvasX: number, canvasY: number): Coords
  toCanvas(screenX: number, screenY: number): Coords
}
```

#### GeometryMath - 几何计算
```typescript
class GeometryMath {
  distance(p1: Coords, p2: Coords): number
  angle(p1: Coords, p2: Coords, p3: Coords): number
  intersection(line1: Line, line2: Line): Coords | null
}
```

---

## 五、状态管理设计

### 5.1 编辑器状态
```typescript
@Component
struct Editor {
  // 变换状态
  @State zoomScale: number = 1.0
  @State offsetX: number = 0
  @State offsetY: number = 0

  // 工具状态
  @State currentTool: ToolType = 'select'
  @State showGrid: boolean = true
  @State showAxis: boolean = true

  // 图形状态
  @State shapes: Shape[] = []
  @State selectedShapeId: string = ''
  @State isDragging: boolean = false
}
```

### 5.2 全局状态
```typescript
// 使用 AppStorage 管理全局状态
AppStorage.setOrCreate('userInfo', null)
AppStorage.setOrCreate('theme', 'light')
AppStorage.setOrCreate('language', 'zh-CN')
```

---

## 六、交互设计

### 6.1 手势操作
| 手势 | 功能 | 实现方式 |
|------|------|----------|
| 单指拖拽 | 平移画板 | PanGesture |
| 双指捏合 | 缩放画板 | PinchGesture |
| 单指点击 | 选择图形/绘制 | onClick |
| 长按 | 显示上下文菜单 | LongPressGesture |

### 6.2 工具切换
```typescript
type ToolType =
  | 'select'      // 选择
  | 'point'       // 画点
  | 'line'        // 画线
  | 'circle'      // 画圆
  | 'rectangle'   // 画矩形
```

---

## 七、渲染流程

### 7.1 Canvas 渲染顺序
```
1. clearRect() - 清空画布
2. fillRect() - 填充背景色
3. drawGrid() - 绘制网格
4. drawAxes() - 绘制坐标轴
5. drawShapes() - 绘制所有图形
6. drawSelection() - 绘制选中状态
7. drawAnnotations() - 绘制标注
```

### 7.2 坐标转换
```typescript
// 画板坐标 -> 屏幕坐标
screenX = (canvasX + offsetX) * zoomScale + centerX
screenY = (canvasY + offsetY) * zoomScale + centerY

// 屏幕坐标 -> 画板坐标
canvasX = (screenX - centerX) / zoomScale - offsetX
canvasY = (screenY - centerY) / zoomScale - offsetY
```

---

## 八、实现路线图

### Phase 1：基础框架 ✅ 已完成
- [x] Index 主页面
- [x] Profile 个人中心
- [x] Editor 画板基础框架
- [x] 网格绘制
- [x] 坐标轴显示
- [x] 缩放和平移

### Phase 2：图形绘制（进行中）
- [x] 图形数据模型定义
- [x] 常量定义（颜色、应用常量）
- [x] 工具选择面板
- [ ] 点工具实现
- [ ] 线段工具实现
- [ ] 圆形工具实现
- [ ] 矩形工具实现
- [ ] 图形渲染器
- [ ] 碰撞检测

### Phase 3：编辑交互
- [ ] 图形选中
- [ ] 图形拖拽
- [ ] 图形删除
- [ ] 撤销/重做

### Phase 4：高级功能
- [ ] 标注和标签
- [ ] 测量工具
- [ ] 辅助线绘制
- [ ] 图形约束

### Phase 5：AI 集成
- [ ] 图像上传
- [ ] 图像识别
- [ ] 识别结果导入
- [ ] AI 解题辅助

### Phase 6：数据管理
- [ ] 保存/加载
- [ ] 历史记录
- [ ] 导出功能

---

## 九、开发规范

### 9.1 命名规范
| 类型 | 命名方式 | 示例 |
|------|----------|------|
| 组件 | PascalCase | `ChatMessage`, `Toolbar` |
| 函数/方法 | camelCase | `drawGrid()`, `handleZoom()` |
| 变量 | camelCase | `zoomScale`, `currentTool` |
| 常量 | UPPER_SNAKE_CASE | `MAX_ZOOM_SCALE`, `GRID_SIZE` |
| 类型 | PascalCase | `ShapeType`, `ChatMessage` |

### 9.2 代码组织
```typescript
// 文件结构顺序
1. Import 语句
2. Interface/Type 定义
3. @Component 装饰器
4. 状态变量
5. 生命周期钩子
6. 私有变量
7. build() 方法
8. @Builder 方法
9. 私有方法
```

### 9.3 注释规范
```typescript
/**
 * 方法说明
 *
 * @param param1 - 参数说明
 * @param param2 - 参数说明
 * @returns 返回值说明
 */
```

---

## 十、注意事项

### 10.1 性能优化
- Canvas 重绘使用 `requestAnimationFrame`（如果支持）
- 避免频繁的状态更新，使用批处理
- 大量图形时使用虚拟列表

### 10.2 兼容性
- 支持不同屏幕尺寸
- 支持横竖屏切换
- 适配深色模式

### 10.3 用户体验
- 提供撤销/重做功能（最少 20 步）
- 操作反馈（加载、成功、错误）
- 键盘快捷键支持

---

## 附录：核心类型定义

```typescript
// ========== 基础类型 ==========
interface Coords {
  x: number
  y: number
}

// ========== 图形相关 ==========
type ShapeType = 'point' | 'line' | 'circle' | 'rectangle' | 'polygon'

interface Shape {
  id: string
  type: ShapeType
  visible: boolean
  selected: boolean
}

// ========== 聊天相关 ==========
interface ChatMessage {
  id: number
  content: string
  isUser: boolean
  timestamp: number
}

// ========== 工具相关 ==========
type ToolType = 'select' | 'point' | 'line' | 'circle' | 'rectangle'
```
