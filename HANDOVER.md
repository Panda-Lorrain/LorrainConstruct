# LorrainConstruct 项目交接文档

> 本文档记录项目架构重构的工作内容，供后续开发参考。

---

## 一、项目背景

### 1.1 原始需求
将项目从 **Canvas 自绘方案** 重构为 **GeoGebra WebView 方案**，实现类似 [MathMover](https://www.mathmover.top/) 的交互式几何功能。

### 1.2 技术选型结论

| 方案 | 优点 | 缺点 | 结论 |
|------|------|------|------|
| Canvas 自绘 | 完全可控 | 开发量大，交互复杂 | ❌ 放弃 |
| WebView + GeoGebra | 功能成熟，交互完善 | 依赖网络/包体积大 | ✅ 采用 |
| WASM 几何引擎 | 高性能 | 需要自己实现 | 🔮 备选 |

---

## 二、本次完成的工作

### 2.1 删除的文件

```
entry/src/main/ets/
├── components/editor/           # 删除整个目录
│   ├── ControlPanel.ets
│   ├── ToolPalette.ets
│   └── Toolbar.ets
│
├── pages/
│   ├── Editor.ets               # Canvas 画板页面
│   └── Profile.ets              # 个人中心页面
│
├── models/
│   ├── Geometry.ets             # 旧几何模型
│   └── Shape.ets                # 旧图形模型
│
├── utils/
│   ├── CanvasHelper.ets         # Canvas 工具
│   └── Coordinate.ets           # 坐标转换
│
└── entrybackupability/
    └── EntryBackupAbility.ets

悬浮工具箱设计方案.md              # 删除
```

### 2.2 新增的文件

```
entry/src/main/ets/
├── components/
│   ├── chat/
│   │   ├── ChatInput.ets        # 聊天输入框组件
│   │   └── ChatMessage.ets      # 消息气泡组件
│   │
│   └── geometry/
│       ├── GeoGebraWeb.ets      # GeoGebra WebView 组件（核心）
│       └── ToolPanel.ets        # 几何工具面板
│
├── services/
│   ├── AIService.ets            # AI 识别 + 对话服务
│   ├── BridgeService.ets        # 原生-JS 桥接服务
│   └── FileService.ets          # 文件导出服务
│
└── models/
    ├── ChatMessage.ets          # 聊天消息模型
    └── GeometryShape.ets        # 几何图形模型 + GGBCommandBuilder

entry/src/main/resources/rawfile/
└── geogebra/
    └── index.html               # GeoGebra HTML 模板
```

### 2.3 更新的文件

| 文件 | 变更内容 |
|------|----------|
| `ARCHITECTURE.md` | 全新架构文档 |
| `pages/Index.ets` | 主页面重构，支持聊天+画板分屏 |
| `constants/AppConstants.ets` | 简化常量 |
| `constants/ColorConstants.ets` | 更新颜色常量 |
| `models/index.ets` | 更新导出 |

### 2.4 Git 状态

```bash
# 查看分支
git branch -a

  canvas-self-draw   # 备份分支：原 Canvas 自绘方案
* master             # 当前分支：GeoGebra WebView 方案

# 切换回 Canvas 方案
git checkout canvas-self-draw
```

---

## 三、当前目录结构

```
entry/src/main/ets/
├── entryability/
│   └── EntryAbility.ets           # 应用入口
│
├── pages/
│   └── Index.ets                  # 主页面（聊天+画板分屏）
│
├── components/
│   ├── chat/
│   │   ├── ChatInput.ets          # 聊天输入框
│   │   └── ChatMessage.ets        # 消息气泡
│   │
│   └── geometry/
│       ├── GeoGebraWeb.ets        # GeoGebra WebView 组件
│       └── ToolPanel.ets          # 几何工具面板
│
├── services/
│   ├── AIService.ets              # AI 服务
│   ├── BridgeService.ets          # 桥接服务
│   └── FileService.ets            # 文件服务
│
├── models/
│   ├── ChatMessage.ets            # 聊天消息
│   ├── GeometryShape.ets          # 几何图形
│   └── index.ets
│
├── constants/
│   ├── AppConstants.ets
│   ├── ColorConstants.ets
│   └── index.ets
│
└── types/
    ├── Coords.ets
    └── index.ets

entry/src/main/resources/rawfile/
└── geogebra/
    └── index.html                 # GeoGebra HTML 模板
```

---

## 四、核心模块说明

### 4.1 GeoGebraWeb.ets（核心组件）

封装 GeoGebra 的 WebView 交互。

```typescript
@Component
struct GeoGebraWeb {
  // 公开方法
  addPoint(name: string, x: number, y: number): Promise<void>
  addLine(name: string, p1: string, p2: string): Promise<void>
  addCircle(name: string, center: string, radius: number): Promise<void>
  evalCommand(command: string): Promise<void>
  evalCommands(commands: string[]): Promise<void>
  exportGGB(): Promise<string>
  importGGB(base64: string): Promise<void>
  clearAll(): Promise<void>

  // 回调
  onReady?: () => void
  onGeometryChange?: (data: string) => void
  onError?: (error: string) => void
}
```

### 4.2 BridgeService.ets

原生与 WebView 的通信桥接。

```typescript
class BridgeService {
  // 调用 JS 方法
  static async callJS(controller, method, ...args): Promise<string>

  // GeoGebra 专用方法
  static async evalGGBCommand(controller, command): Promise<string>
  static async evalGGBCommands(controller, commands): Promise<void>
  static async getGGBBase64(controller): Promise<string>
  static async setGGBBase64(controller, base64): Promise<string>
  static async clearAll(controller): Promise<string>

  // 监听 WebView 事件
  static on(type, callback): void
  static off(type, callback): void
}
```

### 4.3 AIService.ets

AI 服务接口。

```typescript
class AIService {
  // 图像识别 → GeoGebra 命令
  static async recognizeImage(imageUri: string): Promise<RecognitionResult>

  // 数学对话
  static async chat(message: string, context?: ChatContext): Promise<string>

  // 配置
  static configure(config: Partial<AIConfig>): void
}
```

### 4.4 GGBCommandBuilder

GeoGebra 命令构建器（链式调用）。

```typescript
const builder = new GGBCommandBuilder()
  .addPoint('A', 0, 0)
  .addPoint('B', 5, 0)
  .addPoint('C', 2, 4)
  .addPolygon('t', 'A', 'B', 'C')
  .addMidpoint('M', 'A', 'B')
  .setColor('M', 255, 0, 0)

const commands = builder.build()
// ['A = (0, 0)', 'B = (5, 0)', 'C = (2, 4)', 't = Polygon(A, B, C)', 'M = Midpoint(A, B)', 'SetColor(M, 255, 0, 0)']
```

---

## 五、待完成的工作

### Phase 1：基础功能（优先级高）

| 任务 | 文件 | 详细说明 |
|------|------|----------|
| **添加图标资源** | `resources/base/media/` | 需要添加以下图标：<br>`ic_select`, `ic_point`, `ic_segment`, `ic_line`, `ic_circle`, `ic_polygon`, `ic_midpoint`, `ic_intersect`, `ic_perpendicular`, `ic_parallel`, `ic_measure`, `ic_label`, `ic_menu`, `ic_more`, `ic_image`, `ic_camera`, `ic_voice`, `ic_send` |
| **配置 AI API** | `services/AIService.ets` | 替换 `AI_BASE_URL` 和 `apiKey` 为实际值 |
| **实现图片选择** | `pages/Index.ets` | 实现 `handlePickImage()` 方法，使用 `@ohos.file.photoPicker` |
| **实现相机拍照** | `pages/Index.ets` | 实现 `handleCamera()` 方法，使用 `@ohos.multimedia.camera` |

### Phase 2：核心功能

| 任务 | 详细说明 |
|------|----------|
| **AI 图像识别集成** | 1. 拍照/选图后调用 `AIService.recognizeImage(imageUri)`<br>2. 获取返回的 `commands[]`<br>3. 调用 `geoGebraRef.evalCommands(commands)` |
| **GeoGebra 命令格式** | 确保 AI 返回的命令格式与 GeoGebra 兼容，参考命令表 |
| **工具模式联动** | ToolPanel 切换工具时，调用 `ggbApplet.setMode(mode)` |

### Phase 3：导出功能

| 任务 | 文件 | 详细说明 |
|------|------|----------|
| **导出 HTML** | `services/FileService.ets` | 调用 `generateExportHTML(base64)` 生成独立 HTML 文件 |
| **导出 GGB** | `services/FileService.ets` | 调用 `saveBinaryFile(base64, filename)` 保存 .ggb 文件 |
| **分享功能** | - | 使用 `@ohos.share` 调用系统分享 |

### Phase 4：优化

| 任务 | 详细说明 |
|------|----------|
| **GeoGebra 离线资源** | 下载 GeoGebra WASM 到 `rawfile/geogebra/web3d/`，约 15-30MB |
| **加载状态优化** | WebView 加载时显示骨架屏或进度条 |
| **错误处理** | 网络错误、识别失败的 Toast 提示 |
| **性能优化** | 图片压缩后再上传识别 |

---

## 六、GeoGebra 命令参考

### 6.1 常用命令

| 操作 | 命令 | 示例 |
|------|------|------|
| 创建点 | `Name = (x, y)` | `A = (2, 3)` |
| 创建线段 | `Name = Segment(P1, P2)` | `s = Segment(A, B)` |
| 创建直线 | `Name = Line(P1, P2)` | `l = Line(A, B)` |
| 创建圆（圆心+半径） | `Name = Circle(Center, radius)` | `c = Circle(A, 3)` |
| 创建圆（圆心+过点） | `Name = Circle(Center, Point)` | `c = Circle(A, B)` |
| 创建多边形 | `Name = Polygon(P1, P2, ...)` | `poly = Polygon(A, B, C)` |
| 创建交点 | `Name = Intersect(Obj1, Obj2)` | `D = Intersect(l, c)` |
| 创建中点 | `Name = Midpoint(P1, P2)` | `M = Midpoint(A, B)` |
| 创建垂线 | `Name = PerpendicularLine(P, L)` | `p = PerpendicularLine(A, l)` |
| 创建平行线 | `Name = Parallel(P, L)` | `p = Parallel(A, l)` |
| 设置颜色 | `SetColor(Name, R, G, B)` | `SetColor(A, 255, 0, 0)` |
| 显示标签 | `ShowLabel(Name, true/false)` | `ShowLabel(A, true)` |

### 6.2 工具模式对应表

| 工具 | 模式ID | 工具 | 模式ID |
|------|--------|------|--------|
| 选择 | 0 | 点 | 1 |
| 线段 | 2 | 交点 | 3 |
| 直线 | 4 | 垂线 | 8 |
| 平行线 | 9 | 圆 | 6 |
| 多边形 | 16 | 中点 | 18 |

### 6.3 API 方法

```javascript
// 执行命令
ggbApplet.evalCommand('A = (2, 3)')

// 获取 Base64 数据
const base64 = ggbApplet.getBase64()

// 设置 Base64 数据
ggbApplet.setBase64(base64)

// 清空画板
ggbApplet.refresh()

// 设置工具模式
ggbApplet.setMode(1)  // 点工具

// 获取所有对象名
const names = ggbApplet.getAllObjectNames()

// 获取对象类型
const type = ggbApplet.getObjectType('A')

// 获取点坐标
const coords = ggbApplet.getCoords('A')
```

---

## 七、关键代码示例

### 7.1 原生调用 WebView

```typescript
// 在页面中使用 GeoGebraWeb
@Entry
@Component
struct Index {
  private geoGebraRef: GeoGebraWeb | null = null

  build() {
    GeoGebraWeb({
      onReady: () => {
        console.log('GeoGebra 就绪')
      }
    })
  }

  // 添加图形
  async addTriangle() {
    await this.geoGebraRef?.evalCommands([
      'A = (0, 0)',
      'B = (5, 0)',
      'C = (2, 4)',
      't = Polygon(A, B, C)'
    ])
  }

  // 导出
  async export() {
    const base64 = await this.geoGebraRef?.exportGGB()
    await FileService.saveBinaryFile(base64, 'geometry.ggb')
  }
}
```

### 7.2 AI 识别流程

```typescript
async handlePickImage() {
  // 1. 选择图片
  const picker = new photoPicker.PhotoViewPicker()
  const result = await picker.select({ maxSelectNumber: 1 })
  const imageUri = result.photoUris[0]

  // 2. 调用 AI 识别
  const recognition = await AIService.recognizeImage(imageUri)

  // 3. 注入 GeoGebra
  await this.geoGebraRef?.evalCommands(recognition.commands)
}
```

### 7.3 WebView 通知原生

```javascript
// 在 geogebra/index.html 中
function notifyGeometryChange(api) {
  if (window.nativeBridge && window.nativeBridge.onGeometryChange) {
    const data = getGeometryData(api)
    window.nativeBridge.onGeometryChange(JSON.stringify(data))
  }
}
```

---

## 八、参考资源

| 资源 | 链接 |
|------|------|
| GeoGebra 官方文档 | https://wiki.geogebra.org/ |
| GeoGebra 命令参考 | https://wiki.geogebra.org/en/Commands |
| GeoGebra JavaScript API | https://wiki.geogebra.org/en/Reference:JavaScript |
| MathMover（参考实现） | https://www.mathmover.top/ |
| 鸿蒙 WebView 文档 | https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/web-webview-overview |
| 鸿蒙手势处理 | https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-gesture-events-overview |
| 项目架构文档 | `E:\LorrainConstruct\ARCHITECTURE.md` |

---

## 九、注意事项

1. **API Key 安全**：不要在代码中硬编码 API Key，应从环境变量或安全存储读取
2. **图片压缩**：上传识别前压缩图片，减少带宽和识别时间
3. **WebView 权限**：确保 `javaScriptAccess(true)` 和 `domStorageAccess(true)` 已启用
4. **离线资源**：如需离线使用，需下载完整的 GeoGebra WASM 资源（约 15-30MB）
5. **错误处理**：所有异步操作都应有 try-catch 和用户提示

---

*文档更新时间：2025-03-19*
