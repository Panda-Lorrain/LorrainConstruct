import { AppConstants } from '../../constants'

/**
 * 编辑器控制面板组件
 */
@Component
export struct ControlPanel {
  // 状态
  @Prop showGrid: boolean = true
  @Prop zoomScale: number = 1.0

  // 回调事件
  onGridToggle?: () => void
  onZoomIn?: () => void
  onZoomOut?: () => void
  onFitToScreen?: () => void
  onResetView?: () => void

  build() {
    Row() {
      // 网格开关
      Row() {
        Text('显示网格')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.GRAY_600)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onGridToggle) {
              this.onGridToggle()
            }
          })

        // 网格状态指示
        if (this.showGrid) {
          Circle()
            .width(8)
            .height(8)
            .fill(AppConstants.ColorConstants.SECONDARY)
        } else {
          Circle()
            .width(8)
            .height(8)
            .fill(AppConstants.ColorConstants.GRAY_200)
        }
      }

      Blank()

      // 缩放信息
      Text(`缩放: ${this.zoomScale.toFixed(1)}x`)
        .fontSize(12)
        .fontColor(AppConstants.ColorConstants.GRAY_600)

      Blank()

      // 缩放控制按钮组
      Row() {
        // 缩小
        Text('-')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.PRIMARY)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onZoomOut) {
              this.onZoomOut()
            }
          })

        // 放大
        Text('+')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.PRIMARY)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onZoomIn) {
              this.onZoomIn()
            }
          })

        // 适应屏幕
        Text('适应')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.PRIMARY)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onFitToScreen) {
              this.onFitToScreen()
            }
          })
      }

      Blank()

      // 重置视图按钮
      Row() {
        Text('重置视图')
          .fontSize(14)
          .fontColor(AppConstants.ColorConstants.GRAY_600)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onClick(() => {
            if (this.onResetView) {
              this.onResetView()
            }
          })
      }
    }
    .width('100%')
    .height(48)
    .padding({ left: 16, right: 16 })
    .backgroundColor(AppConstants.ColorConstants.BG_PRIMARY)
    .border({ width: { top: 1 }, color: AppConstants.ColorConstants.BORDER })
  }
}
