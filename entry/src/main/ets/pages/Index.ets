import router from '@ohos.router'

@Entry
@Component
struct Index {
  @State pageTitle: string = ''
  @State inputText: string = ''
  @State chatMessages: ChatMessage[] = []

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
        .width(60)
        .height(180)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 12,
          color: '#1A000000',
          offsetX: -2,
          offsetY: 2
        })
        .position({ x: '100%', y: 80 })
        .translate({ x: -76, y: 0 })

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
}

// 聊天消息数据结构
interface ChatMessage {
  id: number
  content: string
  isUser: boolean
  timestamp: number
}
