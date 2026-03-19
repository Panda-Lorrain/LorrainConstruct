# 数学模型连接系统

## 概述

数学模型连接系统实现了将 AI 生成的数学模型通过 HTML 可视化展示到 App 画板的功能。支持纸质题目图像转换和数学模型的导入导出。

## 架构设计

```
AI数学模型网站 → HTML/XML → WebView组件 → BridgeService → GeoGebra画板
     ↑                                              ↓
图像输入 ←─────────────────── AIService ←─────────────── 导出功能
```

## 核心组件

### 1. BridgeService.ets

桥接服务，负责原生与 WebView 之间的通信，已增强支持数学模型功能：

```typescript
// 验证模型格式
BridgeService.validateModel(data): boolean

// 转换为 GeoGebra 命令
BridgeService.shapeToGGBCommand(shape): string
BridgeService.modelToGGBCommands(model): string[]

// 执行模型
BridgeService.evalMath(webController, model): Promise<void>

// 导出模型
BridgeService.modelToXML(model): string
BridgeService.modelToJSON(model): string
```

### 2. MathModelService.ets

数学模型服务，负责模型的解析、导入导出：

```typescript
// 解析模型
MathModelService.parseModel(data): Promise<MathModel>

// 从文件导入
MathModelService.importFromFile(fileUri, options): Promise<MathModel>

// 导出到文件
MathModelService.exportToFile(model, options, context): Promise<string>

// 批量导入到 WebView
MathModelService.importToWebView(context, webController, shapes): Promise<void>
```

### 3. ModelImportDialog.ets

模型导入对话框，支持拖拽上传、文件选择：

- 支持格式：XML、JSON、GGB
- 拖拽上传界面
- 文件预览和验证
- 剪贴板导入（需要额外实现）

### 4. MathEditor.ets

数学编辑器页面，集成所有功能：

- AI 图像识别入口
- 模型导入/导出菜单
- 画板预览和编辑
- 实时错误提示

## 使用指南

### 1. 导入数学模型

```typescript
// 显示导入对话框
ModelImportDialog()
  .onImport((model: MathModel) => {
    // 处理导入的模型
    this.currentModel = model
  })
  .show({
    visible: true,
    onImport: (model) => {},
    onCancel: () => {},
    context: this.context
  })
```

### 2. 导出数学模型

```typescript
// 导出为 JSON
const options: ExportOptions = {
  format: 'json',
  filename: 'model.json',
  includeMetadata: true
}

MathModelService.exportToFile(model, options, this.context)
  .then(fileUri => {
    console.log('导出成功:', fileUri)
  })
```

### 3. 执行 GeoGebra 命令 (View-Only Mode)

```typescript
// Commands are executed during initialization via initialCommands prop
// For model import, use MathModelService.importToWebView()
await MathModelService.importToWebView(context, webController, shapes)
```

### 4. AI 生成模型

```typescript
const prompt = '创建一个半径为50的圆'
const model = await AIService.generateModel(prompt)

if (BridgeService.validateModel(model)) {
  this.currentModel = model
}
```

## 模型格式

### XML 格式

```xml
<?xml version="1.0" encoding="UTF-8"?>
<mathModel version="1.0">
  <shapes>
    <point name="A" x="100" y="200" visible="true" />
    <line name="AB" x1="100" y1="200" x2="300" y2="200" />
    <circle name="C1" x="200" y="200" radius="50" />
  </shapes>
  <metadata>
    <title>我的模型</title>
    <description>一个简单的几何图形</description>
  </metadata>
</mathModel>
```

### JSON 格式

```json
{
  "version": "1.0",
  "shapes": [
    {
      "type": "point",
      "name": "A",
      "x": 100,
      "y": 200,
      "visible": true
    },
    {
      "type": "circle",
      "name": "C1",
      "x": 200,
      "y": 200,
      "radius": 50,
      "visible": true
    }
  ],
  "metadata": {
    "title": "我的模型",
    "description": "一个简单的几何图形"
  }
}
```

## 权限配置

确保在 `module.json5` 中添加必要的权限：

```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET",
      "reason": "网络访问",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    },
    {
      "name": "ohos.permission.READ_MEDIA",
      "reason": "读取媒体文件",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    },
    {
      "name": "ohos.permission.WRITE_MEDIA",
      "reason": "写入媒体文件",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    },
    {
      "name": "ohos.permission.CAMERA",
      "reason": "相机拍照",
      "usedScene": {
        "abilities": ["EntryAbility"],
        "when": "always"
      }
    }
  ]
}
```

## 测试运行

运行测试套件验证功能：

```typescript
import { runTests } from './math-model-test'

// 在 Ability 中调用
onCreate() {
  runTests(this.context)
}
```

## 最佳实践

1. **模型验证**：在导入前始终验证模型格式
2. **错误处理**：使用 try-catch 处理异步操作
3. **性能优化**：对大型模型使用批量操作
4. **内存管理**：及时清除不再使用的模型缓存

## 故障排除

### 常见问题

1. **导入失败**
   - 检查文件格式是否正确
   - 验证模型 JSON/XML 结构
   - 确认文件权限

2. **WebView 通信失败**
   - 检查 WebView 是否初始化完成
   - 确认 Bridge 注册正确
   - 验证 JavaScript 方法名

3. **AI 生成失败**
   - 检查网络连接
   - 验证 AI 服务配置
   - 确认提示词格式

### 调试技巧

1. 使用 `console.log` 输出调试信息
2. 使用 `BridgeService` 的错误监听功能
3. 检查 WebView 控制台的 JavaScript 错误

## 扩展功能

### 自定义形状类型

扩展 `GeometryShape` 接口支持新的形状：

```typescript
interface GeometryShape {
  // ... 基础属性
  type: 'custom' // 新类型
  customProps?: CustomShapeProps
}
```

### 自定义导出格式

添加新的导出格式支持：

```typescript
// 在 MathModelService 中添加
export async function exportToCustomFormat(
  model: MathModel,
  format: 'custom'
): Promise<string> {
  // 实现自定义格式导出
}
```

## 示例项目

完整的示例代码请参考：
- `entry/src/main/ets/pages/Editor.ets` - 数学编辑器
- `entry/src/main/ets/components/web/ModelImportDialog.ets` - 导入对话框
- `math-model-test.ets` - 测试用例