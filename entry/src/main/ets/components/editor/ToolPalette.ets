import { AppConstants, ColorConstants } from '../../constants'

/**
 * 工具项接口
 */
interface ToolItem {
  key: string
  label: string
  icon: string
}

/**
 * 工具切换回调类型
 */
type ToolChangeCallback = (tool: string) => void

/**
 * 工具面板组件
 */
@Component
export struct ToolPalette {
  // 当前选中的工具
  @Prop currentTool: string

  // 工具切换回调
  onToolChange?: ToolChangeCallback

  // 工具列表
  private tools: ToolItem[] = [
    { key: 'select', label: '选择', icon: '✓' },
    { key: 'point', label: '点', icon: '●' },
    { key: 'line', label: '线', icon: '─' },
    { key: 'circle', label: '圆', icon: '○' },
    { key: 'rectangle', label: '矩形', icon: '▭' },
    { key: 'polygon', label: '多边形', icon: '⬟' },
  ]

  build() {
    Column() {
      Row({ space: 4 }) {
        ForEach(this.tools, (tool: ToolItem) => {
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
        .fontColor(isSelected ? ColorConstants.PRIMARY : ColorConstants.GRAY_600)

      // 标签
      Text(label)
        .fontSize(12)
        .fontColor(isSelected ? ColorConstants.PRIMARY : ColorConstants.GRAY_600)
        .margin({ left: 4 })
    }
    .width(60)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(isSelected ? '#E8F0FE' : 'transparent')
    .border({
      width: 1,
      color: isSelected ? ColorConstants.PRIMARY : ColorConstants.BORDER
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
