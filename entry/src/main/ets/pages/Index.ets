import router from '@ohos.router'

@Entry
@Component
struct Index {
  @State pageTitle: string = ''
  @State inputText: string = ''
  @State chatMessages: ChatMessage[] = []
  @State isDrawerOpen: boolean = false
  @State drawerOffset: number = 0
  private drawerWidth: number = 280

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩层（侧边栏打开时显示）
      if (this.isDrawerOpen) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.4)')
          .zIndex(10)
          .onClick(() => {
            this.closeDrawer()
          })
      }

      // 主内容区域（带偏移）
      Column() {
        // 顶部区域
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
        .backgroundColor('#FFFFFF')

        // 聊天消息区域
        Scroll() {
          Column() {
            // 聊天消息列表
            ForEach(this.chatMessages, (message: ChatMessage) => {
              this.ChatItem(message)
            })
          }
          .width('100%')
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Auto)
        .backgroundColor('#FFFFFF')
        .padding({ bottom: 120 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.Pink)
      .offset({ x: this.drawerOffset })
      .zIndex(5)
      .gesture(
        PanGesture({ direction: PanDirection.Horizontal })
          .onActionStart(() => {
            // 可以在这里添加开始滑动的逻辑
          })
          .onActionUpdate((event: GestureEvent) => {
            if (event.offsetX > 0 && !this.isDrawerOpen) {
              // 向右滑动打开侧边栏
              this.drawerOffset = Math.min(event.offsetX, this.drawerWidth)
            } else if (event.offsetX < 0 && this.isDrawerOpen) {
              // 向左滑动关闭侧边栏
              this.drawerOffset = Math.max(this.drawerWidth + event.offsetX, 0)
            }
          })
          .onActionEnd(() => {
            // 滑动结束，判断是否完全打开或关闭
            if (this.drawerOffset > this.drawerWidth / 2) {
              this.openDrawer()
            } else {
              this.closeDrawer()
            }
          })
      )

      // 底部圆角矩形输入区域
      Row() {
        // 输入框
        TextInput({ placeholder: '', text: this.inputText })
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F5F5F5')
          .borderRadius(20)
          .border({ width: 0 })
          .padding({ left: 16, right: 16 })
          .fontSize(15)
          .margin({ left: 16 })
          .onChange((value: string) => {
            this.inputText = value
          })

        // 图片上传按钮
        Image($r('app.media.ic_add'))
          .width(24)
          .height(24)
          .margin({ left: 12, right: 12 })
          .onClick(() => {
            // TODO: 实现图片上传功能
          })

        // 语音输入按钮 / 发送按钮
        if (this.inputText.trim().length > 0) {
          // 发送按钮
          Button()
            .width(40)
            .height(40)
            .borderRadius(20)
            .backgroundColor('#020204')
            .margin({ right: 16 })
            .onClick(() => {
              this.sendMessage()
            })
        } else {
          // 语音输入按钮
          Image($r('app.media.ic_voice'))
            .width(24)
            .height(24)
            .margin({ left: 12, right: 16 })
            .onClick(() => {
              // TODO: 实现语音输入功能
            })
        }
      }
      .width('90%')
      .height(64)
      .backgroundColor('#FFFFFF')
      .borderRadius(28)
      .shadow({
        radius: 16,
        color: '#1A000000',
        offsetX: 6,
        offsetY: 6
      })
      .margin({ bottom: 6 })
      .offset({ x: this.drawerOffset })
      .zIndex(5)

      // 侧边栏
      Column() {
        this.SidebarContent()
      }
      .width(this.drawerWidth)
      .height('100%')
      .backgroundColor('#FFFFFF')
      .position({ x: 0, y: 0 })
      .zIndex(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  // 侧边栏内容
  @Builder SidebarContent() {
    Column() {
      // 侧边栏头部
      Row() {
        Text('菜单')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor('#020204')
      }
      .width('100%')
      .height(56)
      .padding({ left: 24, top: 8, bottom: 8 })
      .backgroundColor('#FFFFFF')

      Divider()
        .color('#F0F0F0')

      // 侧边栏菜单项
      Column() {
        this.SidebarItem('新建对话')
        this.SidebarItem('历史记录')
        this.SidebarItem('设置')
        this.SidebarItem('关于')
      }
      .width('100%')

      Blank()
    }
    .width('100%')
    .height('100%')
  }

  // 侧边栏菜单项
  @Builder SidebarItem(text: string) {
    Row() {
      Text(text)
        .fontSize(16)
        .fontColor('#020204')
    }
    .width('100%')
    .height(48)
    .padding({ left: 24, right: 24 })
    .onClick(() => {
      this.closeDrawer()
      // TODO: 处理菜单项点击
    })
  }

  // 打开侧边栏
  openDrawer() {
    this.isDrawerOpen = true
    this.drawerOffset = this.drawerWidth
  }

  // 关闭侧边栏
  closeDrawer() {
    this.isDrawerOpen = false
    this.drawerOffset = 0
  }

  // 切换侧边栏
  toggleDrawer() {
    if (this.isDrawerOpen) {
      this.closeDrawer()
    } else {
      this.openDrawer()
    }
  }

  // 聊天消息项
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
    .padding({ top: 12, bottom: 12 })
  }

  // 消息气泡
  @Builder MessageBubble(content: string, isUser: boolean) {
    Text(content)
      .fontSize(15)
      .lineHeight(22)
      .fontColor(isUser ? '#FFFFFF' : '#020204')
      .padding(16)
      .borderRadius(16)
      .backgroundColor(isUser ? '#020204' : '#F5F5F5')

  }

  // 发送消息
  sendMessage() {
    if (this.inputText.trim().length === 0) {
      return
    }

    // 添加用户消息
    this.chatMessages.push({
      id: this.chatMessages.length,
      content: this.inputText,
      isUser: true,
      timestamp: new Date().getTime()
    })

    // 清空输入框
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
