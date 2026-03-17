import { AppConstants } from '../../constants'

/**
 * 工具面板组件
 */
@Component
export struct ToolPalette {
  // 当前选中的工具
  @Prop currentTool: string

  // 工具切换回调
  onToolChange?: (tool: string) => void

  // 工具列表
  private tools: Array<{ key: string; label: string; icon: string }> = [
    { key: AppConstants.TOOL_TYPE.SELECT, label: '选择', icon: '✓' },
    { key: AppConstants.TOOL_TYPE.POINT, label: '点', icon: '●' },
    { key: AppConstants.TOOL_TYPE.LINE, label: '线', icon: '─' },
    { key: AppConstants.TOOL_TYPE.CIRCLE, label: '圆', icon: '○' },
    { key: AppConstants.TOOL_TYPE.RECTANGLE, label: '矩形', icon: '▭' },
    { key: AppConstants.TOOL_TYPE.POLYGON, label: '多边形', icon: '⬟' },
  ]

  build() {
    Column() {
      Row({ space: 4 }) {
        ForEach(this.tools, (tool) => {
          this.ToolButton(tool.key, tool.label, tool.icon, tool.key === this.currentTool)
        })
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 8, bottom: 8 })
  }

  /**
   * 工具按钮
   */
  @Builder ToolButton(tool: string, label: string, icon: string, isSelected: boolean) {
    Row() {
      // 图标
      Text(icon)
        .fontSize(16)
        .fontColor(isSelected ? AppConstants.ColorConstants.PRIMARY : AppConstants.ColorConstants.GRAY_600)

      // 标签
      Text(label)
        .fontSize(12)
        .fontColor(isSelected ? AppConstants.ColorConstants.PRIMARY : AppConstants.ColorConstants.GRAY_600)
        .margin({ left: 4 })
    }
    .width(60)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(isSelected ? '#E8F0FE' : 'transparent')
    .border({
      width: 1,
      color: isSelected ? AppConstants.ColorConstants.PRIMARY : AppConstants.ColorConstants.BORDER
    })
    .borderRadius(8)
    .padding({ left: 8, right: 8 })
    .onClick(() => {
      if (this.onToolChange) {
        this.onToolChange(tool)
      }
    })
  }
}
