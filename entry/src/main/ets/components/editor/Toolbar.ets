import router from '@ohos.router'

/**
 * 编辑器工具栏组件
 */
@Component
export struct Toolbar {
  /**
   * 工具栏回调事件
   */
  onBack?: () => void

  build() {
    Row() {
      // 返回按钮
      Text('返回')
        .fontSize(14)
        .fontColor('#020204')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onClick(() => {
          if (this.onBack) {
            this.onBack()
          } else {
            router.back()
          }
        })

      Blank()

      // 工具组
      Text('工具')
        .fontSize(14)
        .fontColor('#5C5E5C')
    }
    .width('100%')
    .height(48)
    .padding({ left: 12, right: 12 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }
}
