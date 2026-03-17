import router from '@ohos.router'
import display from '@ohos.display'

// 贴边方向类型
type DockEdge = 'left' | 'right' | 'none'

@Entry
@Component
struct Index {
  @State pageTitle: string = ''
  @State inputText: string = ''
  @State chatMessages: ChatMessage[] = []

  // ========== 悬浮工具箱状态 ==========
  @State toolboxX: number = 300          // 工具箱 X 坐标
  @State toolboxY: number = 80           // 工具箱 Y 坐标
  @State dockedEdge: DockEdge = 'none' // 贴边方向
  @State isDocked: boolean = false      // 是否贴边
  @State isExpanded: boolean = false    // 是否展开

  // ========== 常量 ==========
  private toolboxWidth: number = 60       // 工具箱宽度
  private toolboxHalfWidth: number = 30     // 半圆宽度
  private dockThreshold: number = 50     // 贴边阈值
  private screenHeight: number = display.getDefaultDisplaySync().height
  private screenWidth: number = display.getDefaultDisplaySync().width

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // ========== 顶部栏 ==========
      Column() {
        Row() {
          Image($r('app.media.ic_list'))
            .width(24)
            .height(24)
            .margin({ left: 16 })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/Profile'
              })
            })

          Blank()

          Text(this.pageTitle)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#020204')

          Blank()

          Image($r('app.media.ic_add'))
            .width(24)
            .height(24)
            .margin({ right: 16 })
        }
        .width('100%')
        .height(56)
        .backgroundColor(Color.White)
      }
      .width('100%')
      .position({ x: 0, y: 0 })

      // ========== 中间聊天消息区域 ==========
      Scroll() {
        Column() {
          ForEach(this.chatMessages, (message: ChatMessage) => {
            this.ChatItem(message)
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding({ top: 70, bottom: 80 })
      .scrollBar(BarState.Auto)
      .backgroundColor(Color.White)

      // ========== 右侧悬浮圆角矩形 ==========
      Column()
        .width(this.isDocked && !this.isExpanded ? this.toolboxHalfWidth : this.toolboxWidth)
        .height(180)
        .backgroundColor('#FFFFFF')
        .borderRadius({
          topLeft: this.isDocked && this.dockedEdge === 'left' && !this.isExpanded ? 9999 : 16,
          topRight: this.isDocked && this.dockedEdge === 'right' && !this.isExpanded ? 9999 : 16,
          bottomLeft: this.isDocked && this.dockedEdge === 'left' && !this.isExpanded ? 9999 : 16,
          bottomRight: this.isDocked && this.dockedEdge === 'right' && !this.isExpanded ? 9999 : 16
        })
        .shadow({
          radius: 12,
          color: '#1A000000',
          offsetX: -2,
          offsetY: 2
        })
        .position({ x: this.toolboxX, y: this.toolboxY })
        .gesture(
          PanGesture()
            .onActionUpdate((event: GestureEvent) => {
              // 更新位置
              this.toolboxX += event.offsetX
              this.toolboxY += event.offsetY

              // 限制 Y 在屏幕范围内
              this.toolboxY = Math.max(0, Math.min(this.toolboxY, this.screenHeight - 180))
            })
            .onActionEnd(() => {
              // 松手，判定是否贴边
              this.checkDocking()
            })
        )
        .onClick(() => {
          // 点击切换展开/收起
          if (this.isDocked) {
            if (this.isExpanded) {
              this.collapseToolbox()
            } else {
              this.expandToolbox()
            }
          }
        })

      // ========== 底部栏 ==========
      Row() {
        TextInput({ placeholder: '输入消息...', text: this.inputText })
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .border({ width: 0 })
          .padding({ left: 16, right: 16 })
          .fontSize(15)
          .margin({ left: 16 })
          .onChange((value: string) => {
            this.inputText = value
          })

        Image($r('app.media.ic_add'))
          .width(24)
          .height(24)
          .margin({ left: 12, right: 12 })
          .onClick(() => {
            // TODO: 图片上传
          })

        if (this.inputText.trim().length > 0) {
          Button('发送')
            .fontSize(14)
            .height(36)
            .padding({ left: 16, right: 16 })
            .borderRadius(18)
            .backgroundColor('#020204')
            .margin({ right: 16 })
            .onClick(() => {
              this.sendMessage()
            })
        } else {
          Image($r('app.media.ic_voice'))
            .width(24)
            .height(24)
            .margin({ right: 16 })
            .onClick(() => {
              // TODO: 语音输入
            })
        }
      }
      .width('90%')
      .height(64)
      .backgroundColor(Color.White)
      .borderRadius(28)
      .shadow({
        radius: 16,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 4
      })
      .margin({ bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  // ========== 聊天消息项 ==========
  @Builder ChatItem(message: ChatMessage) {
    Row() {
      if (message.isUser) {
        Blank()
        this.MessageBubble(message.content, true)
      } else {
        this.MessageBubble(message.content, false)
        Blank()
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12, left: 16, right: 90 })
  }

  // ========== 消息气泡 ==========
  @Builder MessageBubble(content: string, isUser: boolean) {
    Text(content)
      .fontSize(15)
      .lineHeight(22)
      .fontColor(isUser ? '#FFFFFF' : '#020204')
      .padding(16)
      .borderRadius(16)
      .backgroundColor(isUser ? '#020204' : '#FFFFFF')
  }

  // ========== 发送消息 ==========
  sendMessage() {
    if (this.inputText.trim().length === 0) {
      return
    }

    this.chatMessages.push({
      id: this.chatMessages.length,
      content: this.inputText,
      isUser: true,
      timestamp: new Date().getTime()
    })

    this.inputText = ''
  }

  // ========== 贴边判定 ==========
  checkDocking() {
    // 判定是否贴左边
    if (this.toolboxX <= this.dockThreshold) {
      this.dockedEdge = 'left'
      this.isDocked = true
      this.isExpanded = false
      this.toolboxX = -this.toolboxHalfWidth  // 只显示右半圆
    }
    // 判定是否贴右边
    else if (this.toolboxX >= this.screenWidth - this.toolboxWidth - this.dockThreshold) {
      this.dockedEdge = 'right'
      this.isDocked = true
      this.isExpanded = false
      this.toolboxX = this.screenWidth - this.toolboxHalfWidth  // 只显示左半圆
    }
    // 不贴边
    else {
      this.dockedEdge = 'none'
      this.isDocked = false
      this.isExpanded = true
    }
  }

  // ========== 展开工具箱 ==========
  expandToolbox() {
    this.isExpanded = true
    if (this.dockedEdge === 'left') {
      this.toolboxX = 0
    } else if (this.dockedEdge === 'right') {
      this.toolboxX = this.screenWidth - this.toolboxWidth
    }
  }

  // ========== 收起工具箱 ==========
  collapseToolbox() {
    this.isExpanded = false
    if (this.dockedEdge === 'left') {
      this.toolboxX = -this.toolboxHalfWidth
    } else if (this.dockedEdge === 'right') {
      this.toolboxX = this.screenWidth - this.toolboxHalfWidth
    }
  }
}

// 聊天消息数据结构
interface ChatMessage {
  id: number
  content: string
  isUser: boolean
  timestamp: number
}
