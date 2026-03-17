@Entry
@Component
struct Profile {
  build() {
    Column() {
      // 顶部区域
      Row() {

        Text('个人中心')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#020204')

        Blank()
      }
      .width('100%')
      .height(56)
      .backgroundColor('#FFFFFF')

      // 内容区域
      Column() {
        Text('个人中心内容')
          .fontSize(16)
          .fontColor('#5C5E5C')
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}
