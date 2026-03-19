/**
 * 文件服务
 * 处理导出和存储功能
 */

import fs from '@ohos.file.fs'
import { common } from '@kit.AbilityKit'

/**
 * 导出格式
 */
export type ExportFormat = 'html' | 'ggb' | 'png'

/**
 * 导出选项
 */
export interface ExportOptions {
  format: ExportFormat
  filename?: string
  includeLabels?: boolean
}

/**
 * 文件服务类
 */
export class FileService {
  private static context: common.UIAbilityContext | null = null

  /**
   * 初始化服务
   */
  static init(context: common.UIAbilityContext): void {
    FileService.context = context
  }

  /**
   * 获取保存目录
   */
  static getSaveDirectory(): string {
    if (!FileService.context) {
      throw new Error('FileService 未初始化')
    }
    return FileService.context.filesDir
  }

  /**
   * 保存文件
   *
   * @param content - 文件内容
   * @param filename - 文件名
   * @returns 文件路径
   */
  static async saveFile(content: string, filename: string): Promise<string> {
    const dir = FileService.getSaveDirectory()
    const filePath = `${dir}/${filename}`

    const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY)
    fs.writeSync(file.fd, content)
    fs.closeSync(file)

    return filePath
  }

  /**
   * 保存二进制文件
   *
   * @param data - 二进制数据（Base64）
   * @param filename - 文件名
   * @returns 文件路径
   */
  static async saveBinaryFile(data: string, filename: string): Promise<string> {
    const dir = FileService.getSaveDirectory()
    const filePath = `${dir}/${filename}`

    // Base64 解码为 ArrayBuffer
    const buffer = FileService.base64ToArrayBuffer(data)

    const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY)
    fs.writeSync(file.fd, buffer)
    fs.closeSync(file)

    return filePath
  }

  /**
   * 读取文件
   *
   * @param filePath - 文件路径
   * @returns 文件内容
   */
  static async readFile(filePath: string): Promise<string> {
    const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY)
    const stat = fs.statSync(filePath)
    const buffer = new ArrayBuffer(stat.size)
    fs.readSync(file.fd, buffer)
    fs.closeSync(file)

    return String.fromCharCode(...new Uint8Array(buffer))
  }

  /**
   * 删除文件
   */
  static async deleteFile(filePath: string): Promise<void> {
    if (fs.accessSync(filePath)) {
      fs.unlinkSync(filePath)
    }
  }

  /**
   * 检查文件是否存在
   */
  static fileExists(filePath: string): boolean {
    try {
      return fs.accessSync(filePath)
    } catch {
      return false
    }
  }

  /**
   * 生成带时间戳的文件名
   */
  static generateFilename(prefix: string, extension: string): string {
    const now = new Date()
    const timestamp = `${now.getFullYear()}${pad(now.getMonth() + 1)}${pad(now.getDate())}_${pad(now.getHours())}${pad(now.getMinutes())}${pad(now.getSeconds())}`
    return `${prefix}_${timestamp}.${extension}`
  }

  /**
   * 生成导出 HTML 内容
   *
   * @param ggbBase64 - GeoGebra Base64 数据
   * @returns HTML 内容
   */
  static generateExportHTML(ggbBase64: string): string {
    return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>几何图形 - LorrainConstruct</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { background: #1a1a2e; }
    #ggb-element { width: 100vw; height: 100vh; }
  </style>
</head>
<body>
  <div id="ggb-element"></div>
  <script src="https://www.geogebra.org/apps/deployggb.js"></script>
  <script>
    const ggbApplet = new GGBApplet({
      "appName": "classic",
      "width": window.innerWidth,
      "height": window.innerHeight,
      "showToolBar": true,
      "showAlgebraInput": true,
      "language": "zh"
    }, true);

    ggbApplet.inject('ggb-element');

    ggbApplet.setOnInitCallback(function() {
      ggbApplet.setBase64('${ggbBase64}');
    });
  </script>
</body>
</html>`
  }

  /**
   * Base64 转 ArrayBuffer
   */
  private static base64ToArrayBuffer(base64: string): ArrayBuffer {
    const binaryString = atob(base64)
    const bytes = new Uint8Array(binaryString.length)
    for (let i = 0; i < binaryString.length; i++) {
      bytes[i] = binaryString.charCodeAt(i)
    }
    return bytes.buffer
  }
}

/**
 * 补零
 */
function pad(n: number): string {
  return n.toString().padStart(2, '0')
}

// 注意：atob 在某些环境可能不可用，需要 polyfill
declare function atob(input: string): string
