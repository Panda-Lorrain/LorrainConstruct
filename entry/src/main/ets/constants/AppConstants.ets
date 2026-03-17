/**
 * 图形类型
 */
export interface ShapeType {
  POINT: string
  LINE: string
  RAY: string
  CIRCLE: string
  ARC: string
  RECTANGLE: string
  POLYGON: string
  TEXT: string
  ANGLE: string
}

/**
 * 工具类型
 */
export interface ToolType {
  SELECT: string
  POINT: string
  LINE: string
  RAY: string
  CIRCLE: string
  ARC: string
  RECTANGLE: string
  POLYGON: string
  TEXT: string
  MEASURE: string
  LABEL: string
}

/**
 * 操作类型
 */
export interface ActionType {
  CREATE: string
  UPDATE: string
  DELETE: string
  SELECT: string
  MOVE: string
  RESIZE: string
  ROTATE: string
}

/**
 * 事件类型
 */
export interface EventType {
  SHAPE_CREATE: string
  SHAPE_UPDATE: string
  SHAPE_DELETE: string
  SHAPE_SELECT: string
  TOOL_CHANGE: string
  ZOOM_CHANGE: string
  PAN_START: string
  PAN_END: string
}

/**
 * 存储键
 */
export interface StorageKey {
  USER_SETTINGS: string
  DRAWING_HISTORY: string
  DRAWING_TEMPLATES: string
  USER_PREFERENCES: string
}

/**
 * 字体大小
 */
export interface FontSize {
  SMALL: number
  NORMAL: number
  LARGE: number
  X_LARGE: number
  XX_LARGE: number
}

/**
 * 边距
 */
export interface Padding {
  SMALL: number
  NORMAL: number
  LARGE: number
  X_LARGE: number
  XX_LARGE: number
}

/**
 * 圆角
 */
export interface BorderRadius {
  SMALL: number
  NORMAL: number
  LARGE: number
  X_LARGE: number
  XX_LARGE: number
  ROUND: number
}

/**
 * 应用常量定义
 */
export class AppConstants {
  // ========== 应用信息 ==========
  static readonly APP_NAME = '几何图形编辑器'
  static readonly VERSION = '1.0.0'
  static readonly PACKAGE_NAME = 'com.example.lorrainconstruct'

  // ========== 画板设置 ==========
  static readonly DEFAULT_ZOOM_SCALE = 1.0         // 默认缩放
  static readonly MIN_ZOOM_SCALE = 0.1             // 最小缩放
  static readonly MAX_ZOOM_SCALE = 10.0            // 最大缩放
  static readonly GRID_SIZE = 20                   // 默认网格大小
  static readonly GRID_ENABLED = true              // 默认启用网格

  // ========== 工具设置 ==========
  static readonly SELECT_TOLERANCE = 10            // 选择容差（像素）
  static readonly POINT_RADIUS = 6                 // 点半径
  static readonly LINE_WIDTH = 2                   // 线条宽度
  static readonly ARC_RADIUS = 20                  // 标注弧半径

  // ========== 画布设置 ==========
  static readonly CANVAS_BG_COLOR = '#FFFFFF'       // 画布背景色
  static readonly GRID_COLOR = '#E5E7EB'            // 网格颜色
  static readonly AXIS_COLOR = '#020204'             // 坐标轴颜色
  static readonly AXIS_LINE_WIDTH = 1              // 坐标轴线宽
  static readonly GRID_LINE_WIDTH = 0.5             // 网格线宽

  // ========== 动画设置 ==========
  static readonly ANIMATION_DURATION = 300         // 动画时长（毫秒）
  static readonly ANIMATION_CURVE = 'ease-out'     // 动画曲线

  // ========== 图形类型 ==========
  static readonly SHAPE_TYPE: ShapeType = {
    POINT: 'point',
    LINE: 'line',
    RAY: 'ray',
    CIRCLE: 'circle',
    ARC: 'arc',
    RECTANGLE: 'rectangle',
    POLYGON: 'polygon',
    TEXT: 'text',
    ANGLE: 'angle'
  }

  // ========== 工具类型 ==========
  static readonly TOOL_TYPE: ToolType = {
    SELECT: 'select',       // 选择
    POINT: 'point',         // 画点
    LINE: 'line',           // 画线
    RAY: 'ray',             // 画射线
    CIRCLE: 'circle',       // 画圆
    ARC: 'arc',             // 画弧
    RECTANGLE: 'rectangle', // 画矩形
    POLYGON: 'polygon',     // 画多边形
    TEXT: 'text',           // 文字
    MEASURE: 'measure',     // 测量
    LABEL: 'label'          // 标签
  }

  // ========== 操作类型 ==========
  static readonly ACTION_TYPE: ActionType = {
    CREATE: 'create',
    UPDATE: 'update',
    DELETE: 'delete',
    SELECT: 'select',
    MOVE: 'move',
    RESIZE: 'resize',
    ROTATE: 'rotate'
  }

  // ========== 事件类型 ==========
  static readonly EVENT_TYPE: EventType = {
    SHAPE_CREATE: 'shape:created',
    SHAPE_UPDATE: 'shape:updated',
    SHAPE_DELETE: 'shape:deleted',
    SHAPE_SELECT: 'shape:selected',
    TOOL_CHANGE: 'tool:changed',
    ZOOM_CHANGE: 'zoom:changed',
    PAN_START: 'pan:start',
    PAN_END: 'pan:end'
  }

  // ========== 存储键 ==========
  static readonly STORAGE_KEY: StorageKey = {
    USER_SETTINGS: 'user_settings',
    DRAWING_HISTORY: 'drawing_history',
    DRAWING_TEMPLATES: 'drawing_templates',
    USER_PREFERENCES: 'user_preferences'
  }

  // ========== 字体大小 ==========
  static readonly FONT_SIZE: FontSize = {
    SMALL: 12,
    NORMAL: 14,
    LARGE: 16,
    X_LARGE: 18,
    XX_LARGE: 24
  }

  // ========== 边距 ==========
  static readonly PADDING: Padding = {
    SMALL: 8,
    NORMAL: 12,
    LARGE: 16,
    X_LARGE: 24,
    XX_LARGE: 32
  }

  // ========== 圆角 ==========
  static readonly BORDER_RADIUS: BorderRadius = {
    SMALL: 4,
    NORMAL: 8,
    LARGE: 12,
    X_LARGE: 16,
    XX_LARGE: 24,
    ROUND: 9999 // 圆角
  }
}
