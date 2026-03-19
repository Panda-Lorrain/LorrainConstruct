/**
 * 编辑器页面
 */

@Entry
@Component
struct Editor {
  @State content: string = ''

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('编辑器')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FFFFFF')

      // 编辑区域
      TextArea({ placeholder: '在此输入内容...', text: $$this.content })
        .width('100%')
        .layoutWeight(1)
        .margin(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
