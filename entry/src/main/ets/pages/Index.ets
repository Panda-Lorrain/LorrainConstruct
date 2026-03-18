/**
 * 主页面 - 聊天 + 几何画板
 */

import { ChatMessage, createUserMessage, createAIMessage } from '../models/ChatMessage'
import { GGBCommandBuilder } from '../models/GeometryShape'
import { ChatInput } from '../components/chat/ChatInput'
import { ChatMessageBubble } from '../components/chat/ChatMessage'
import { GeoGebraWeb } from '../components/geometry/GeoGebraWeb'
import { ToolPanel, GeometryTool } from '../components/geometry/ToolPanel'
import { AIService } from '../services/AIService'
import { FileService } from '../services/FileService'

/**
 * 视图模式
 */
type ViewMode = 'chat' | 'geometry' | 'split'

@Entry
@Component
struct Index {
  // ========== 聊天状态 ==========
  @State chatMessages: ChatMessage[] = []
  @State inputText: string = ''
  @State isAILoading: boolean = false

  // ========== 几何画板状态 ==========
  @State currentTool: GeometryTool = 'select'
  @State isGeoGebraReady: boolean = false

  // ========== 视图状态 ==========
  @State viewMode: ViewMode = 'split'
  @State isDrawerOpen: boolean = false

  // ========== GeoGebra 组件引用 ==========
  private geoGebraRef: GeoGebraWeb | null = null
  private scroller: Scroller = new Scroller()

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        // 顶部栏
        this.Header()

        // 主内容区域
        if (this.viewMode === 'split') {
          // 分屏模式
          Row() {
            // 左侧：聊天区域
            this.ChatArea()

            // 右侧：几何画板
            this.GeometryArea()
          }
          .layoutWeight(1)
        } else if (this.viewMode === 'chat') {
          // 纯聊天模式
          this.ChatArea()
            .layoutWeight(1)
        } else {
          // 纯几何模式
          this.GeometryArea()
            .layoutWeight(1)
        }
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
      Image($r('app.media.ic_menu'))
        .width(24)
        .height(24)
        .margin({ left: 16 })
        .onClick(() => {
          this.isDrawerOpen = !this.isDrawerOpen
        })

      Blank()

      // 视图切换
      Row() {
        this.ViewModeButton('聊天', 'chat')
        this.ViewModeButton('分屏', 'split')
        this.ViewModeButton('画板', 'geometry')
      }
      .backgroundColor('#E0E0E0')
      .borderRadius(20)
      .padding(2)

      Blank()

      // 更多按钮
      Image($r('app.media.ic_more'))
        .width(24)
        .height(24)
        .margin({ right: 16 })
        .onClick(() => {
          // TODO: 显示更多选项
        })
    }
    .width('100%')
    .height(56)
    .backgroundColor('#FFFFFF')
  }

  // ========== 视图切换按钮 ==========
  @Builder ViewModeButton(label: string, mode: ViewMode) {
    Text(label)
      .fontSize(14)
      .fontColor(this.viewMode === mode ? '#FFFFFF' : '#020204')
      .padding({ left: 16, right: 16, top: 6, bottom: 6 })
      .borderRadius(18)
      .backgroundColor(this.viewMode === mode ? '#4ecca3' : Color.Transparent)
      .onClick(() => {
        this.viewMode = mode
      })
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
    }
    .width(this.viewMode === 'split' ? '40%' : '100%')
    .height('100%')
  }

  // ========== 几何画板区域 ==========
  @Builder GeometryArea() {
    Column() {
      // 工具栏
      ToolPanel({
        currentTool: $currentTool,
        onToolChange: (tool) => this.handleToolChange(tool)
      })

      // GeoGebra 画板
      GeoGebraWeb({
        config: {
          showToolBar: true,
          showAlgebraInput: true,
          language: 'zh'
        },
        onReady: () => {
          this.isGeoGebraReady = true
          console.info('GeoGebra 就绪')
        },
        onGeometryChange: (data) => {
          console.info('图形变化:', data)
        },
        onError: (error) => {
          console.error('GeoGebra 错误:', error)
        }
      })
    }
    .width(this.viewMode === 'split' ? '60%' : '100%')
    .height('100%')
    .backgroundColor('#1a1a2e')
  }

  // ========== 事件处理 ==========

  /**
   * 发送消息
   */
  private async handleSend(text: string): Promise<void> {
    // 添加用户消息
    const userMsg = createUserMessage(text)
    this.chatMessages.push(userMsg)
    this.scrollToBottom()

    // 显示 AI 加载状态
    this.isAILoading = true

    try {
      // 调用 AI 服务
      const reply = await AIService.chat(text, {
        history: this.chatMessages.slice(-10).map(m => ({
          role: m.isUser ? 'user' : 'assistant',
          content: m.content
        }))
      })

      // 添加 AI 回复
      const aiMsg = createAIMessage(reply)
      this.chatMessages.push(aiMsg)
      this.scrollToBottom()
    } catch (error) {
      console.error('AI 对话失败:', error)
      // 添加错误消息
      const errorMsg = createAIMessage('抱歉，发生了错误，请稍后重试。')
      this.chatMessages.push(errorMsg)
    } finally {
      this.isAILoading = false
    }
  }

  /**
   * 选择图片
   */
  private async handlePickImage(): Promise<void> {
    // TODO: 实现图片选择
    // 1. 调用 PhotoPicker 选择图片
    // 2. 调用 AIService.recognizeImage 识别
    // 3. 将识别结果注入 GeoGebra
  }

  /**
   * 拍照
   */
  private async handleCamera(): Promise<void> {
    // TODO: 实现相机拍照
  }

  /**
   * 工具切换
   */
  private handleToolChange(tool: GeometryTool): void {
    if (!this.isGeoGebraReady) {
      return
    }

    // 映射到 GeoGebra 工具
    const toolMap: Record<GeometryTool, string> = {
      'select': '0',
      'point': '1',
      'segment': '2',
      'line': '4',
      'circle': '6',
      'polygon': '16',
      'midpoint': '18',
      'intersect': '3',
      'perpendicular': '8',
      'parallel': '9',
      'measure': '',
      'label': ''
    }

    const ggbTool = toolMap[tool]
    if (ggbTool && this.geoGebraRef) {
      // 设置 GeoGebra 工具模式
      this.geoGebraRef.evalCommand(`SetMode(${ggbTool})`)
    }
  }

  /**
   * 滚动到底部
   */
  private scrollToBottom(): void {
    this.scroller.scrollEdge(Edge.Bottom)
  }
}
