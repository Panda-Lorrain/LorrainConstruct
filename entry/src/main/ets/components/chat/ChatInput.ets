/**
 * 聊天输入框组件
 */

/**
 * 输入框组件
 */
@Component
export struct ChatInput {
  /** 输入内容 */
  @Link inputText: string

  /** 发送回调 */
  onSend?: (text: string) => void

  /** 图片选择回调 */
  onPickImage?: () => void

  /** 相机回调 */
  onCamera?: () => void

  build() {
    Row() {
      // 图片按钮
      SymbolGlyph($r('sys.media.AI_phone'))
        .fontSize(24)
        .fontColor(['#9E9E9E'])
        .margin({ left: 16 })
        .onClick(() => {
          this.onPickImage?.()
        })

      // 相机按钮
      SymbolGlyph($r('sys.symbol.camera'))
        .fontSize(24)
        .fontColor(['#9E9E9E'])
        .margin({ left: 12 })
        .onClick(() => {
          this.onCamera?.()
        })

      // 输入框
      TextInput({ placeholder: '输入问题、描述或 /画板 生成画板...', text: this.inputText })
        .layoutWeight(1)
        .height(40)
        .backgroundColor('#F5F5F5')
        .borderRadius(20)
        .border({ width: 0 })
        .padding({ left: 16, right: 16 })
        .fontSize(15)
        .margin({ left: 12 })
        .onChange((value: string) => {
          this.inputText = value
        })
        .onSubmit(() => {
          this.handleSend()
        })

      // 发送按钮
      if (this.inputText.trim().length > 0) {
        Button() {
          SymbolGlyph($r('sys.symbol.paperplane'))
            .fontSize(20)
            .fontColor([Color.White])
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .backgroundColor('#4ecca3')
        .margin({ left: 8, right: 16 })
        .onClick(() => {
          this.handleSend()
        })
      } else {
        // 语音按钮
        SymbolGlyph($r('sys.symbol.mic'))
          .fontSize(24)
          .fontColor(['#9E9E9E'])
          .margin({ left: 8, right: 16 })
          .onClick(() => {
            // TODO: 语音输入
          })
      }
    }
    .width('100%')
    .height(60)
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 24, topRight: 24 })
    .shadow({
      radius: 16,
      color: '#1A000000',
      offsetX: 0,
      offsetY: -4
    })
  }

  private handleSend(): void {
    if (this.inputText.trim().length === 0) {
      return
    }
    this.onSend?.(this.inputText.trim())
    this.inputText = ''
  }
}
