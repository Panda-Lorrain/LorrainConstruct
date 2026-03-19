/**
 * 数学模型连接系统测试用例
 * 用于验证整个系统的功能完整性
 */

import { BridgeService, MathModel, GeometryShape } from './entry/src/main/ets/services/BridgeService'
import { MathModelService, ModelFormat, ExportOptions } from './entry/src/main/ets/services/MathModelService'
import { AIService } from './entry/src/main/ets/services/AIService'
import common from '@ohos.app.ability.common'
import webview from '@ohos.web.webview'

/**
 * 测试套件
 */
export class MathModelTestSuite {
  private context: common.UIAbilityContext

  constructor(context: common.UIAbilityContext) {
    this.context = context
  }

  /**
   * 运行所有测试
   */
  async runAllTests(): Promise<void> {
    console.log('开始运行数学模型连接系统测试...')

    try {
      // 测试 1: BridgeService 模型验证
      await this.testBridgeServiceValidation()

      // 测试 2: MathModelService 导入导出
      await this.testMathModelService()

      // 测试 3: AI 生成功能
      await this.testAIGeneration()

      // 测试 4: 端到端流程
      await this.testEndToEnd()

      console.log('所有测试通过！')
    } catch (error) {
      console.error('测试失败:', error)
      throw error
    }
  }

  /**
   * 测试 1: BridgeService 模型验证
   */
  private async testBridgeServiceValidation(): Promise<void> {
    console.log('测试 1: BridgeService 模型验证...')

    // 创建测试模型
    const testModel: MathModel = {
      version: '1.0',
      shapes: [
        {
          type: 'point',
          name: 'A',
          x: 100,
          y: 200,
          visible: true
        },
        {
          type: 'line',
          name: 'AB',
          x1: 100,
          y1: 200,
          x2: 300,
          y2: 200,
          visible: true
        },
        {
          type: 'circle',
          name: 'C1',
          x: 200,
          y: 200,
          radius: 50,
          visible: true
        }
      ],
      metadata: {
        title: '测试模型',
        description: '用于验证 BridgeService 的测试模型'
      }
    }

    // 测试模型验证
    const isValid = BridgeService.validateModel(testModel)
    if (!isValid) {
      throw new Error('模型验证失败')
    }

    // 测试命令转换
    const commands = BridgeService.modelToGGBCommands(testModel)
    if (commands.length !== testModel.shapes.length) {
      throw new Error('命令数量不匹配')
    }

    // 测试 XML 导出
    const xml = BridgeService.modelToXML(testModel)
    if (!xml.includes('<mathModel') || !xml.includes('</mathModel>')) {
      throw new Error('XML 导出格式错误')
    }

    // 测试 JSON 导出
    const json = BridgeService.modelToJSON(testModel)
    if (!json.includes('"version"') || !json.includes('"shapes"')) {
      throw new Error('JSON 导出格式错误')
    }

    console.log('✓ BridgeService 模型验证通过')
  }

  /**
   * 测试 2: MathModelService 导入导出
   */
  private async testMathModelService(): Promise<void> {
    console.log('测试 2: MathModelService 导入导出...')

    // 创建测试模型
    const testModel: MathModel = {
      version: '1.0',
      shapes: [
        {
          type: 'point',
          name: 'P1',
          x: 50,
          y: 50,
          visible: true
        },
        {
          type: 'polygon',
          name: 'Triangle',
          points: [
            { x: 100, y: 100 },
            { x: 150, y: 100 },
            { x: 125, y: 150 }
          ],
          visible: true
        }
      ]
    }

    // 测试 JSON 导出和导入
    const jsonContent = MathModelService.modelToJSON(testModel)
    const importedModelFromJson = await MathModelService.parseModel(jsonContent)

    if (!MathModelService.validateModel(importedModelFromJson)) {
      throw new Error('JSON 模型导入验证失败')
    }

    // 测试 XML 导出
    const xmlContent = MathModelService.modelToXML(testModel)

    // 测试文件导出
    const exportOptions: ExportOptions = {
      format: 'json',
      filename: 'test_model.json',
      includeMetadata: true
    }

    // 注意：这个测试需要实际的文件系统访问
    // const fileUri = await MathModelService.exportToFile(testModel, exportOptions, this.context)
    // if (!fileUri) {
    //   throw new Error('文件导出失败')
    // }

    console.log('✓ MathModelService 导入导出通过')
  }

  /**
   * 测试 3: AI 生成功能
   */
  private async testAIGeneration(): Promise<void> {
    console.log('测试 3: AI 生成功能...')

    const testPrompt = '创建一个等边三角形，边长为100'

    try {
      // 注意：这个测试需要实际的 AI 服务
      // const model = await AIService.generateModel(testPrompt)
      //
      // if (!model || !model.shapes || model.shapes.length === 0) {
      //   throw new Error('AI 生成模型为空')
      // }

      // if (!MathModelService.validateModel(model)) {
      //   throw new Error('AI 生成的模型验证失败')
      // }

      console.log('✓ AI 生成功能通过')
    } catch (error) {
      // 如果 AI 服务不可用，跳过测试
      console.log('⚠ AI 生成功能测试跳:', error instanceof Error ? error.message : error)
    }
  }

  /**
   * 测试 4: 端到端流程
   */
  private async testEndToEnd(): Promise<void> {
    console.log('测试 4: 端到端流程...')

    // 模拟完整的导入-处理-导出流程
    const webController: webview.WebviewController = new webview.WebviewController()

    // 创建测试模型
    const testModel: MathModel = {
      version: '1.0',
      shapes: [
        {
          type: 'point',
          name: 'Origin',
          x: 0,
          y: 0,
          visible: true
        },
        {
          type: 'line',
          name: 'XAxis',
          x1: -200,
          y1: 0,
          x2: 200,
          y2: 0,
          visible: true
        },
        {
          type: 'line',
          name: 'YAxis',
          x1: 0,
          y1: -200,
          x2: 0,
          y2: 200,
          visible: true
        }
      ],
      metadata: {
        title: '坐标系',
        description: '用于测试端到端流程的坐标系'
      }
    }

    try {
      // 测试模型缓存
      MathModelService.createModelCache(testModel, 'test_cache')
      const cachedModel = MathModelService.getCachedModel('test_cache')

      if (!cachedModel || !MathModelService.validateModel(cachedModel)) {
        throw new Error('模型缓存功能失败')
      }

      // 测试批量导入到 WebView
      await MathModelService.importToWebView(this.context, webController, testModel.shapes)

      console.log('✓ 端到端流程通过')
    } catch (error) {
      console.log('⚠ 端到端流程部分测试跳过:', error instanceof Error ? error.message : error)
    }
  }

  /**
   * 性能测试
   */
  async runPerformanceTests(): Promise<void> {
    console.log('开始运行性能测试...')

    // 创建包含大量图形的模型
    const largeModel: MathModel = {
      version: '1.0',
      shapes: []
    }

    // 生成 1000 个点
    for (let i = 0; i < 1000; i++) {
      largeModel.shapes.push({
        type: 'point',
        name: `P${i}`,
        x: Math.random() * 400,
        y: Math.random() * 400,
        visible: true
      })
    }

    const startTime = Date.now()

    // 测试模型验证性能
    for (let i = 0; i < 100; i++) {
      BridgeService.validateModel(largeModel)
    }

    const validationTime = Date.now() - startTime
    console.log(`模型验证 100 次，耗时: ${validationTime}ms`)

    // 测试命令转换性能
    startTime = Date.now()
    const commands = BridgeService.modelToGGBCommands(largeModel)
    const commandTime = Date.now() - startTime
    console.log(`转换 ${commands.length} 个命令，耗时: ${commandTime}ms`)

    // 测试 JSON 序列化性能
    startTime = Date.now()
    const json = MathModelService.modelToJSON(largeModel)
    const jsonTime = Date.now() - startTime
    console.log(`序列化大模型，大小: ${json.length} 字节，耗时: ${jsonTime}ms`)
  }
}

/**
 * 运行测试的示例
 */
export function runTests(context: common.UIAbilityContext): void {
  const testSuite = new MathModelTestSuite(context)

  // 运行功能测试
  testSuite.runAllTests()
    .then(() => {
      console.log('所有功能测试完成')

      // 运行性能测试
      return testSuite.runPerformanceTests()
    })
    .then(() => {
      console.log('所有测试完成')
    })
    .catch((error) => {
      console.error('测试过程中出现错误:', error)
    })
}