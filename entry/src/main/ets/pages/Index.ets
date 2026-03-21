/**
 * 主页面 - 聊天 + 几何画板集成
 */

import { ChatMessage, createUserMessage, createAIMessage,createGeometryMessage  } from '../models/ChatMessage'
import { ChatInput } from '../components/chat/ChatInput'
import { ChatMessageBubble } from '../components/chat/ChatMessage'
import { AIService } from '../services/AIService'

/**
 * 历史消息格式
 */
interface HistoryMessageForAI {
  role: 'user' | 'assistant'
  content: string
}

@Entry
@Component
struct Index {
  // ========== 聊天状态 ==========
  @State chatMessages: ChatMessage[] = []
  @State inputText: string = ''
  @State isAILoading: boolean = false

  // ========== 侧边栏状态 ==========
  @State isDrawerOpen: boolean = false

  // ========== Scroller ==========
  private scroller: Scroller = new Scroller()

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        // 顶部栏
        this.Header()

        // 聊天区域（默认全屏）
        this.ChatArea()
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')

      // 底部输入框
      ChatInput({
        inputText: $inputText,
        onSend: (text) => this.handleSend(text),
        onPickImage: () => this.handlePickImage(),
        onCamera: () => this.handleCamera()
      })
    }
    .width('100%')
    .height('100%')
  }

  // ========== 顶部栏 ==========
  @Builder Header() {
    Row() {
      // 菜单按钮
      SymbolGlyph($r('sys.symbol.line_3_horizontal'))
        .fontSize(24)
        .fontColor([Color.Black])
        .margin({ left: 16 })
        .onClick(() => {
          this.isDrawerOpen = !this.isDrawerOpen
        })

      Blank()

      // 标题
      Text('洛兰构')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#020204')

      Blank()

      // 更多按钮
      SymbolGlyph($r('sys.symbol.ellipsis_circle'))
        .fontSize(24)
        .fontColor([Color.Black])
        .margin({ right: 16 })
        .onClick(() => {
          // TODO: 显示更多选项
        })
    }
    .width('100%')
    .height(56)
    .backgroundColor('#FFFFFF')
  }

  // ========== 聊天区域 ==========
  @Builder ChatArea() {
    Column() {
      // 消息列表
      List({ scroller: this.scroller }) {
        ForEach(this.chatMessages, (message: ChatMessage) => {
          ListItem() {
            ChatMessageBubble({
              message: message,
              showTime: true
            })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FFFFFF')
      .padding({ top: 8, bottom: 80 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('95%')
  }

  // ========== 事件处理 ==========

  /**
   * 发送消息
   */
  private async handleSend(text: string): Promise<void> {
    // 检查是否是 /画板 命令
    if (text.trim() === '/DB' || text.trim() === '/geometry') {
      // 添加用户消息（显示命令）
      const userMsg = createUserMessage(text)
      this.chatMessages.push(userMsg)
      this.scrollToBottom()

      // 直接添加几何画板消息
      const geometryMsg = createGeometryMessage('已为您创建几何画板')
      this.chatMessages.push(geometryMsg)
      this.scrollToBottom()
      return
    }

    // 添加用户消息
    const userMsg = createUserMessage(text)
    this.chatMessages.push(userMsg)
    this.scrollToBottom()

    // 显示 AI 加载状态
    this.isAILoading = true

    try {
      console.info('[Index] 发送消息到 AI:', text)

      // 调用 AI 服务
      const historyMessages: HistoryMessageForAI[] = this.chatMessages.slice(-10).map((m: ChatMessage): HistoryMessageForAI => ({
        role: m.isUser ? 'user' : 'assistant',
        content: m.content
      }))

      console.info('[Index] 历史消息数量:', historyMessages.length)

      const response = await AIService.chat(text, {
        history: historyMessages
      })

      console.info('[Index] AI 回复:', response.reply)
      console.info('[Index] 几何命令数量:', response.geometryCommands?.length)

      // 根据是否有几何命令决定消息类型
      if (response.geometryCommands && response.geometryCommands.length > 0) {
        // 有几何命令，创建画板消息
        const geometryMsg = createGeometryMessage(response.reply, response.geometryCommands)
        this.chatMessages.push(geometryMsg)
      } else {
        // 普通文本回复
        const aiMsg = createAIMessage(response.reply)
        this.chatMessages.push(aiMsg)
      }
      this.scrollToBottom()
    } catch (error) {
      console.error('[Index] AI 对话失败:', JSON.stringify(error))
      // 添加错误消息，显示具体错误
      const errorMsg = createAIMessage('抱歉，发生了错误: ' + JSON.stringify(error))
      this.chatMessages.push(errorMsg)
    } finally {
      this.isAILoading = false
    }
  }

  /**
   * 选择图片
   */
  private async handlePickImage(): Promise<void> {
    try {
      console.info('[Index] 开始选择图片')

      // 导入 ImageService
      const ImageModule = await import('../services/ImageService')
      const ImageService = ImageModule.ImageService

      // 选择图片
      const imageUri = await ImageService.selectImage()
      console.info('[Index] 已选择图片:', imageUri)

      // 添加用户消息（包含图片）
      const userMsg = createUserMessage('请帮我分析这道题目', imageUri)
      this.chatMessages.push(userMsg)
      this.scrollToBottom()

      // 显示加载状态
      this.isAILoading = true

      console.info('[Index] 开始分析图片...')

      // 调用 AI 分析
      const result = await AIService.analyzeImage(imageUri)

      console.info('[Index] 分析结果:', result.text)
      console.info('[Index] 模型形状数量:', result.model.shapes?.length)

      // 转换 MathModel 为命令
      const MathModelModule = await import('../services/MathModelService')
      const MathModelService = MathModelModule.MathModelService
      const commands = MathModelService.toGGBCommands(result.model.shapes)

      console.info('[Index] 生成的命令数量:', commands.length)

      // 添加 AI 回复消息
      const aiMsg = createGeometryMessage(result.text, commands)
      this.chatMessages.push(aiMsg)
      this.scrollToBottom()

    } catch (error) {
      console.error('[Index] 图片处理失败:', JSON.stringify(error))
      const errorMsg = createAIMessage('抱歉，图片处理失败: ' + JSON.stringify(error))
      this.chatMessages.push(errorMsg)
      this.scrollToBottom()
    } finally {
      this.isAILoading = false
    }
  }

  /**
   * 拍照
   */
  private async handleCamera(): Promise<void> {
    // TODO: 实现相机拍照
  }

  /**
   * 滚动到底部
   */
  private scrollToBottom(): void {
    this.scroller.scrollEdge(Edge.Bottom)
  }
}
