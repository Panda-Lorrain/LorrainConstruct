/**
 * 几何工具面板
 */

/**
 * 工具类型
 */
export type GeometryTool =
  | 'select'      // 选择
  | 'point'       // 画点
  | 'segment'     // 画线段
  | 'line'        // 画直线
  | 'circle'      // 画圆
  | 'polygon'     // 画多边形
  | 'midpoint'    // 中点
  | 'intersect'   // 交点
  | 'perpendicular' // 垂线
  | 'parallel'    // 平行线
  | 'measure'     // 测量
  | 'label'       // 标签

/**
 * 工具定义
 */
interface ToolDefinition {
  id: GeometryTool
  symbolName: string
  label: string
  ggbTool?: string
}

/**
 * 工具面板组件
 */
@Component
export struct ToolPanel {
  /** 当前选中的工具 */
  @Link currentTool: GeometryTool

  /** 工具切换回调 */
  onToolChange?: (tool: GeometryTool) => void

  /** 工具列表 */
  private tools: ToolDefinition[] = [
    { id: 'select', symbolName: 'sys.symbol.hand_point_right', label: '选择', ggbTool: '0' },
    { id: 'point', symbolName: 'sys.symbol.circle_fill', label: '点', ggbTool: '1' },
    { id: 'segment', symbolName: 'sys.symbol.line_diagonal', label: '线段', ggbTool: '2' },
    { id: 'line', symbolName: 'sys.symbol.line_3_horizontal', label: '直线', ggbTool: '4' },
    { id: 'circle', symbolName: 'sys.symbol.circle', label: '圆', ggbTool: '6' },
    { id: 'polygon', symbolName: 'sys.symbol.pentagon', label: '多边形', ggbTool: '16' },
    { id: 'midpoint', symbolName: 'sys.symbol.scope', label: '中点', ggbTool: '18' },
    { id: 'intersect', symbolName: 'sys.symbol.arrow_up_bin', label: '交点', ggbTool: '3' },
    { id: 'perpendicular', symbolName: 'sys.symbol.arrow_up_right', label: '垂线', ggbTool: '8' },
    { id: 'parallel', symbolName: 'sys.symbol.arrow_right', label: '平行线', ggbTool: '9' },
    { id: 'measure', symbolName: 'sys.symbol.ruler', label: '测量' },
    { id: 'label', symbolName: 'sys.symbol.tag', label: '标签' }
  ]

  build() {
    Row() {
      ForEach(this.tools, (tool: ToolDefinition) => {
        this.ToolButton(tool)
      })
    }
    .width('100%')
    .height(56)
    .backgroundColor('#FFFFFF')
    .padding({ left: 8, right: 8 })
    .justifyContent(FlexAlign.Start)
  }

  @Builder ToolButton(tool: ToolDefinition) {
    Column() {
      SymbolGlyph($r(tool.symbolName))
        .fontSize(24)
        .fontColor([this.currentTool === tool.id ? '#4ecca3' : '#9E9E9E'])

      Text(tool.label)
        .fontSize(10)
        .fontColor(this.currentTool === tool.id ? '#4ecca3' : '#9E9E9E')
        .margin({ top: 4 })
    }
    .width(48)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .borderRadius(8)
    .backgroundColor(this.currentTool === tool.id ? '#E8F5E9' : Color.Transparent)
    .onClick(() => {
      this.currentTool = tool.id
      this.onToolChange?.(tool.id)
    })
  }
}
