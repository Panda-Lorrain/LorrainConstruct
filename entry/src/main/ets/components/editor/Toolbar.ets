import router from '@ohos.router'
import { AppConstants } from '../../constants'

/**
 * 编辑器工具栏组件
 */
@Component
export struct Toolbar {
  /**
   * 当前选中的工具
   */
  @Prop currentTool: string

  /**
   * 工具切换回调
   */
  onToolChange?: (tool: string) => void

  /**
   * 返回回调
   */
  onBack?: () => void

  build() {
    Column() {
      Row() {
        // 返回按钮
        Text('返回')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.GRAY_900)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onBack) {
              this.onBack()
            } else {
              router.back()
            }
          })

        Blank()

        // 工具标题
        Text('工具')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.GRAY_600)
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppConstants.ColorConstants.BG_PRIMARY)
      .border({ width: { bottom: 1 }, color: AppConstants.ColorConstants.BORDER })
    }
    .width('100%')
  }
}
