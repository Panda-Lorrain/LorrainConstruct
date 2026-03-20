# LorrainConstruct 后端 API 测试文档

## 测试概述

本文档用于手动测试 LorrainConstruct 后端服务的所有 API 端点。

**测试环境要求**:
- Node.js 20+
- 服务运行在 `http://localhost:3000`
- 测试工具: curl、Postman 或其他 HTTP 客户端

---

## 1. 启动服务

### 1.1 安装依赖（首次运行）
```bash
cd E:\LorrainConstruct\lorrain-backend
npm install
```

### 1.2 启动开发服务器
```bash
npm run dev
```

### 验证点
- [ ] 终端显示 `[nodemon] starting ts-node src/index.ts`
- [ ] 没有报错信息
- [ ] 端口 3000 被正确监听

---

## 2. 健康检查接口测试

### API 信息
| 项目 | 值 |
|------|-----|
| 端点 | `GET /health` |
| 描述 | 检查服务是否正常运行 |
| 认证 | 无需认证 |

### 2.1 正常请求

**测试命令**:
```bash
curl http://localhost:3000/health
```

**预期响应**:
```json
{
  "status": "ok",
  "timestamp": "2026-03-21T00:00:00.000Z",
  "version": "1.0.0"
}
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] `status` 字段值为 `"ok"`
- [ ] `timestamp` 字段为有效的 ISO 8601 时间格式
- [ ] `version` 字段值为 `"1.0.0"`

---

## 3. 图片分析接口测试

### API 信息
| 项目 | 值 |
|------|-----|
| 端点 | `POST /api/analyze-image` |
| 描述 | 分析图片中的数学内容，返回 MathModel |
| Content-Type | `application/json` |

### 请求参数

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| image | string | ✅ | 图片数据（Base64 或 URL） |
| mode | string | ❌ | 分析模式：`fast`（默认）或 `detailed` |

### 3.1 正常请求 - Fast 模式

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/analyze-image ^
  -H "Content-Type: application/json" ^
  -d "{\"image\":\"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==\",\"mode\":\"fast\"}"
```

**预期响应**:
```json
{
  "success": true,
  "text": "这是一道关于三角形的题目...",
  "model": {
    "version": "1.0",
    "shapes": [...],
    "metadata": {...}
  }
}
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] `success` 字段值为 `true`
- [ ] `text` 字段包含分析描述文本
- [ ] `model.version` 字段存在
- [ ] `model.shapes` 是一个数组
- [ ] `model.shapes` 数组中的每个元素包含 `name`、`type` 字段

### 3.2 正常请求 - Detailed 模式

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/analyze-image ^
  -H "Content-Type: application/json" ^
  -d "{\"image\":\"data:image/png;base64,test\",\"mode\":\"detailed\"}"
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] 响应结构与 fast 模式相同

### 3.3 异常请求 - 缺少 image 参数

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/analyze-image ^
  -H "Content-Type: application/json" ^
  -d "{}"
```

**预期响应**:
```json
{
  "success": false,
  "error": "Image data is required"
}
```

### 验证点
- [ ] HTTP 状态码为 400
- [ ] `success` 字段值为 `false`
- [ ] `error` 字段包含错误描述

### 3.4 异常请求 - 无效的 mode 值

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/analyze-image ^
  -H "Content-Type: application/json" ^
  -d "{\"image\":\"test\",\"mode\":\"invalid\"}"
```

### 验证点
- [ ] HTTP 状态码为 400 或返回验证错误

---

## 4. 对话接口测试

### API 信息
| 项目 | 值 |
|------|-----|
| 端点 | `POST /api/chat` |
| 描述 | 与 AI 进行对话，支持几何作图命令 |
| Content-Type | `application/json` |

### 请求参数

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| message | string | ✅ | 用户消息（最大 4000 字符） |
| history | array | ❌ | 历史对话记录 |
| geometryState | string | ❌ | 当前几何状态 |

### history 数组元素结构
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| role | string | ✅ | 角色：`user` 或 `assistant` |
| content | string | ✅ | 消息内容 |

### 4.1 正常请求 - 简单消息

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "{\"message\":\"画一个三角形\"}"
```

**预期响应**:
```json
{
  "reply": "我可以帮助你创建几何图形...",
  "geometryCommands": []
}
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] `reply` 字段包含 AI 回复文本
- [ ] `geometryCommands` 字段存在（可为空数组）

### 4.2 正常请求 - 带历史记录

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "{\"message\":\"把三角形改成红色\",\"history\":[{\"role\":\"user\",\"content\":\"画一个三角形\"},{\"role\":\"assistant\",\"content\":\"好的，已创建三角形ABC\"}]}"
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] `reply` 字段包含回复

### 4.3 正常请求 - 带几何状态

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "{\"message\":\"删除点A\",\"geometryState\":\"points:A(1,2),B(3,4)\"}"
```

### 验证点
- [ ] HTTP 状态码为 200

### 4.4 异常请求 - 缺少 message 参数

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "{}"
```

**预期响应**:
```json
{
  "success": false,
  "error": "Message is required"
}
```

### 验证点
- [ ] HTTP 状态码为 400
- [ ] `success` 字段值为 `false`
- [ ] `error` 字段包含错误描述

### 4.5 异常请求 - history 格式错误

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "{\"message\":\"test\",\"history\":[{\"role\":\"invalid\",\"content\":\"test\"}]}"
```

### 验证点
- [ ] HTTP 状态码为 400（验证失败）

---

## 5. 图像识别接口测试

### API 信息
| 项目 | 值 |
|------|-----|
| 端点 | `POST /recognize` |
| 描述 | 识别图片中的几何图形，返回 GeoGebra 命令 |
| Content-Type | `application/json` |

### 请求参数

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| image | string | ✅ | 图片数据（Base64 或 URL） |
| output | string | ❌ | 输出格式：`geogebra`（默认）或 `json` |

### 5.1 正常请求 - GeoGebra 输出

**测试命令**:
```bash
curl -X POST http://localhost:3000/recognize ^
  -H "Content-Type: application/json" ^
  -d "{\"image\":\"data:image/png;base64,test\",\"output\":\"geogebra\"}"
```

**预期响应**:
```json
{
  "text": "识别到几何图形：三角形 ABC",
  "commands": [
    "A = (2, 3)",
    "B = (-1, 1)",
    "C = (3, -2)",
    "polygon(A, B, C)"
  ],
  "confidence": 0.95
}
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] `text` 字段包含识别描述
- [ ] `commands` 是一个字符串数组
- [ ] `commands` 数组包含有效的 GeoGebra 命令格式
- [ ] `confidence` 是 0-1 之间的数值

### 5.2 正常请求 - JSON 输出

**测试命令**:
```bash
curl -X POST http://localhost:3000/recognize ^
  -H "Content-Type: application/json" ^
  -d "{\"image\":\"test\",\"output\":\"json\"}"
```

### 验证点
- [ ] HTTP 状态码为 200
- [ ] 响应结构相同

### 5.3 异常请求 - 缺少 image 参数

**测试命令**:
```bash
curl -X POST http://localhost:3000/recognize ^
  -H "Content-Type: application/json" ^
  -d "{}"
```

**预期响应**:
```json
{
  "success": false,
  "error": "Image data is required"
}
```

### 验证点
- [ ] HTTP 状态码为 400
- [ ] `success` 字段值为 `false`

---

## 6. 错误处理测试

### 6.1 404 Not Found

**测试命令**:
```bash
curl http://localhost:3000/nonexistent
```

**预期响应**:
```json
{
  "success": false,
  "error": "Not Found: GET /nonexistent"
}
```

### 验证点
- [ ] HTTP 状态码为 404
- [ ] 响应包含错误信息

### 6.2 错误的 HTTP 方法

**测试命令**:
```bash
curl -X DELETE http://localhost:3000/api/chat
```

### 验证点
- [ ] 返回 404 或 405 错误

### 6.3 无效的 JSON 格式

**测试命令**:
```bash
curl -X POST http://localhost:3000/api/chat ^
  -H "Content-Type: application/json" ^
  -d "invalid json"
```

### 验证点
- [ ] HTTP 状态码为 400
- [ ] 返回错误信息

---

## 7. MathModel 数据结构验证

当调用 `/api/analyze-image` 成功时，返回的 `model` 字段应符合以下结构：

### GeometryShape 类型
| type 值 | 必需字段 | 说明 |
|---------|---------|------|
| `point` | name, type, x, y | 点 |
| `line` | name, type, x1, y1, x2, y2 | 直线 |
| `segment` | name, type, x1, y1, x2, y2 | 线段 |
| `circle` | name, type, x, y, radius | 圆 |
| `polygon` | name, type, points | 多边形 |
| `arc` | name, type | 弧 |
| `angle` | name, type | 角 |
| `conic` | name, type, equation | 圆锥曲线 |
| `text` | name, type, text | 文本 |

### 通用字段
| 字段 | 类型 | 说明 |
|------|------|------|
| name | string | 图形名称（如 A, B, line1） |
| type | string | 图形类型 |
| visible | boolean | 是否可见 |
| color | string | 颜色（十六进制，如 #FF0000） |

---

## 8. 测试检查清单汇总

### 基础功能
- [ ] 服务正常启动
- [ ] 健康检查接口返回正常

### 图片分析接口
- [ ] Fast 模式正常工作
- [ ] Detailed 模式正常工作
- [ ] 缺少参数时返回正确错误
- [ ] 无效参数时返回正确错误

### 对话接口
- [ ] 简单消息正常工作
- [ ] 带历史记录正常工作
- [ ] 带几何状态正常工作
- [ ] 缺少参数时返回正确错误
- [ ] 格式错误时返回正确错误

### 图像识别接口
- [ ] GeoGebra 输出正常工作
- [ ] JSON 输出正常工作
- [ ] 缺少参数时返回正确错误

### 错误处理
- [ ] 404 错误正确处理
- [ ] 无效 JSON 正确处理
- [ ] 错误响应格式正确

---

## 9. 测试结果记录

| 测试项 | 状态 | 备注 |
|--------|------|------|
| 服务启动 | ⬜ PASS / ⬜ FAIL | |
| GET /health | ⬜ PASS / ⬜ FAIL | |
| POST /api/analyze-image (fast) | ⬜ PASS / ⬜ FAIL | |
| POST /api/analyze-image (detailed) | ⬜ PASS / ⬜ FAIL | |
| POST /api/analyze-image (无参数) | ⬜ PASS / ⬜ FAIL | |
| POST /api/chat (简单) | ⬜ PASS / ⬜ FAIL | |
| POST /api/chat (带历史) | ⬜ PASS / ⬜ FAIL | |
| POST /api/chat (无参数) | ⬜ PASS / ⬜ FAIL | |
| POST /recognize | ⬜ PASS / ⬜ FAIL | |
| POST /recognize (无参数) | ⬜ PASS / ⬜ FAIL | |
| 404 处理 | ⬜ PASS / ⬜ FAIL | |

---

## 10. 附录：Windows CMD 完整测试脚本

将以下内容保存为 `test-api.bat` 并运行：

```batch
@echo off
echo ========================================
echo LorrainConstruct Backend API Test
echo ========================================

echo.
echo [1/6] Testing Health Check...
curl -s http://localhost:3000/health
echo.

echo.
echo [2/6] Testing Analyze Image (fast)...
curl -s -X POST http://localhost:3000/api/analyze-image -H "Content-Type: application/json" -d "{\"image\":\"test\",\"mode\":\"fast\"}"
echo.

echo.
echo [3/6] Testing Chat...
curl -s -X POST http://localhost:3000/api/chat -H "Content-Type: application/json" -d "{\"message\":\"画一个三角形\"}"
echo.

echo.
echo [4/6] Testing Recognize...
curl -s -X POST http://localhost:3000/recognize -H "Content-Type: application/json" -d "{\"image\":\"test\"}"
echo.

echo.
echo [5/6] Testing Error (missing param)...
curl -s -X POST http://localhost:3000/api/chat -H "Content-Type: application/json" -d "{}"
echo.

echo.
echo [6/6] Testing 404...
curl -s http://localhost:3000/nonexistent
echo.

echo.
echo ========================================
echo Test Complete
echo ========================================
pause
```

---

**文档版本**: 1.0.0
**最后更新**: 2026-03-21
**作者**: Claude Code
