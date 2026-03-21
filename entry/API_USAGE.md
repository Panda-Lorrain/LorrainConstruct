# HarmonyOS App 调用后端 API 使用指南

## 已完成的配置

1. **AIService.ets** - baseUrl 已更新为 `http://10.0.2.2:3000`
   - 模拟器使用 `10.0.2.2` 访问主机的 `localhost`
   - 真机测试时改为电脑的局域网 IP（如 `192.168.1.100:3000`）

2. **EntryAbility.ets** - 应用启动时自动关闭 Mock 模式

3. **module.json5** - 已有 INTERNET 网络权限

---

## 使用方法

### 1. 图片分析

选择图片并分析其中的数学题目：

```typescript
import { AIService } from '../services/AIService'
import { ImageService } from '../services/ImageService'

async function analyzeMathProblem() {
  try {
    // 选择图片
    const imageUri = await ImageService.selectImage()

    // 显示加载状态
    // ...

    // 压缩图片（可选，建议压缩以提高传输速度）
    const compressedUri = await ImageService.compressImage(imageUri, 70)

    // 发送到后端分析
    const result = await AIService.analyzeImage(compressedUri)

    // 处理结果
    console.log('题目描述:', result.text)
    console.log('数学模型:', result.model)

    // 使用 model.shapes 数据渲染几何图形...
  } catch (error) {
    console.error('分析失败:', error)
    // 显示错误提示...
  }
}
```

### 2. AI 对话

与 AI 进行对话交互：

```typescript
import { AIService } from '../services/AIService'

async function chatWithAI(message: string) {
  try {
    const reply = await AIService.chat(message)
    console.log('AI 回复:', reply)

    // 显示在聊天界面...
  } catch (error) {
    console.error('对话失败:', error)
  }
}

// 带历史记录的对话
async function chatWithContext() {
  const history = [
    { role: 'user', content: '画一个三角形' },
    { role: 'assistant', content: '好的，已创建三角形ABC' }
  ]

  const reply = await AIService.chat('把三角形改成红色', { history })
}
```

### 3. 图像识别

识别图片中的几何图形并获取 GeoGebra 命令：

```typescript
import { AIService } from '../services/AIService'
import { ImageService } from '../services/ImageService'

async function recognizeGeometry() {
  try {
    const imageUri = await ImageService.selectImage()
    const result = await AIService.recognizeImage(imageUri)

    console.log('识别结果:', result.text)
    console.log('置信度:', result.confidence)
    console.log('GeoGebra 命令:', result.commands)

    // 执行 GeoGebra 命令
    for (const cmd of result.commands) {
      await this.geoGebraWeb.evalCommand(cmd)
    }
  } catch (error) {
    console.error('识别失败:', error)
  }
}
```

---

## 测试步骤

### 1. 启动后端服务

```bash
cd lorrain-backend
npm run dev
```

确认输出：`Server started on port 3000`

### 2. 启动后端健康检查

```bash
curl http://localhost:3000/health
```

预期响应：
```json
{
  "status": "ok",
  "timestamp": "...",
  "version": "1.0.0"
}
```

### 3. 在 DevEco Studio 中运行 App

### 4. 测试 API 调用

在 App 中调用 API，查看 DevEco Studio 日志输出。

---

## 常见问题

### 模拟器无法连接后端

**问题**：模拟器中 `localhost` 指向模拟器本身，不是电脑

**解决方案**：已配置 `http://10.0.2.2:3000`，这是模拟器访问主机 localhost 的特殊地址

### 真机无法连接后端

**问题**：真机无法访问电脑的 localhost

**解决方案**：
1. 确保手机和电脑在同一 Wi-Fi 网络
2. 查看电脑的局域网 IP（如 `192.168.1.100`）
3. 修改 AIService.ets 中的 baseUrl 为 `http://192.168.1.100:3000`
4. 确保电脑防火墙允许 3000 端口访问

### 网络请求超时

**问题**：图片太大或网络慢

**解决方案**：
1. 使用 `ImageService.compressImage()` 压缩图片
2. 已将超时时间增加到 60 秒
3. 检查网络连接

### CORS 错误

**问题**：跨域请求被阻止

**解决方案**：后端已配置 CORS，确认 `lorrain-backend/src/config/app.config.ts` 中的配置正确

---

## 在 Editor 页面中的集成示例

```typescript
// entry/src/main/ets/pages/Editor.ets

import { AIService } from '../services/AIService'
import { ImageService } from '../services/ImageService'

@Entry
@Component
struct Editor {
  // ... 现有代码

  // 添加图片分析方法
  async analyzeImage() {
    try {
      // 选择图片
      const imageUri = await ImageService.selectImage()

      // 显示加载提示
      this.isAnalyzing = true

      // 压缩并发送分析
      const compressedUri = await ImageService.compressImage(imageUri, 70)
      const result = await AIService.analyzeImage(compressedUri)

      // 处理结果
      this.mathModel = result.model
      this.executeGeoGebraCommands(result.model)

      // 显示分析结果
      this.analysisText = result.text

    } catch (error) {
      console.error('分析失败:', error)
      this.showError('分析失败: ' + error.message)
    } finally {
      this.isAnalyzing = false
    }
  }

  // 执行 GeoGebra 命令
  async executeGeoGebraCommands(model: MathModel) {
    for (const shape of model.shapes) {
      let cmd = ''
      switch (shape.type) {
        case 'point':
          cmd = `${shape.name} = (${shape.x}, ${shape.y})`
          break
        case 'circle':
          cmd = `${shape.name} = Circle((${shape.x}, ${shape.y}), ${shape.radius})`
          break
        // ... 其他图形类型
      }
      if (cmd) {
        await this.geoGebraWeb?.evalCommand(cmd)
      }
    }
  }

  build() {
    Column() {
      // ... 现有 UI

      Button('分析图片')
        .onClick(() => this.analyzeImage())
    }
  }
}
```

---

## API 响应格式

### analyzeImage 响应

```typescript
{
  text: string        // 题目描述
  model: {
    version: string
    shapes: GeometryShape[]
    metadata?: {
      title?: string
      description?: string
    }
  }
}
```

### chat 响应

```typescript
{
  reply: string              // AI 回复文本
  geometryCommands?: string[]  // GeoGebra 命令数组（可选）
}
```

### recognizeImage 响应

```typescript
{
  text: string          // 识别描述
  commands: string[]    // GeoGebra 命令
  confidence: number    // 置信度 (0-1)
}
```

---

## 下一步

1. 确保 Mock 模式已关闭（已在 EntryAbility 中配置）
2. 启动后端服务 `npm run dev`
3. 运行 App 测试 API 调用
4. 根据需要调整 baseUrl（真机测试时）
