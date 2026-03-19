/**
 * 个人资料页面
 */

@Entry
@Component
struct Profile {
  @State userName: string = '用户'
  @State userEmail: string = 'user@example.com'

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('个人资料')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FFFFFF')

      // 头像
      Column() {
        Circle()
          .width(80)
          .height(80)
          .fill('#4ecca3')

        Text(this.userName)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16 })

        Text(this.userEmail)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .margin({ top: 40 })

      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
