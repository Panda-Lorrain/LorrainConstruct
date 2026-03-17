/**
 * 个人中心页面
 */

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
      Scroll() {
        Column({ space: 16 }) {
          // 用户信息卡片
          this.UserInfoCard()

          // 菜单列表
          this.MenuList()
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#F5F5F5')
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  /**
   * 用户信息卡片
   */
  @Builder UserInfoCard() {
    Row() {
      // 头像占位
      Row() {
        Text('头像')
          .fontSize(12)
          .fontColor('#999999')
      }
      .width(60)
      .height(60)
      .borderRadius(30)
      .backgroundColor('#E5E7EB')

      Column({ space: 4 }) {
        Text('用户名')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#020204')

        Text('user@example.com')
          .fontSize(14)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      .layoutWeight(1)

      Blank()

      // 箭头图标
      Text('›')
        .fontSize(24)
        .fontColor('#999999')
    }
    .width('100%')
    .height(88)
    .padding({ left: 16, right: 16 })
    .borderRadius(12)
    .backgroundColor('#FFFFFF')
  }

  /**
   * 菜单列表
   */
  @Builder MenuList() {
    Column() {
      this.MenuItem('设置', 'Settings')
      this.MenuItem('历史记录', 'History')
      this.MenuItem('关于', 'About')
      this.MenuItem('帮助与反馈', 'Help')
    }
    .width('100%')
    .borderRadius(12)
    .backgroundColor('#FFFFFF')
  }

  /**
   * 菜单项
   */
  @Builder MenuItem(title: string, icon: string) {
    Row() {
      // 图标占位
      Row() {
        Text(icon)
          .fontSize(12)
          .fontColor('#999999')
      }
      .width(32)
      .height(32)
      .borderRadius(16)
      .backgroundColor('#F5F5F5')

      Text(title)
        .fontSize(16)
        .fontColor('#020204')
        .margin({ left: 12 })
        .layoutWeight(1)

      Text('›')
        .fontSize(20)
        .fontColor('#999999')
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      // TODO: 处理菜单项点击
    })
  }
}
