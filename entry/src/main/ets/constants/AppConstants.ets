/**
 * 应用常量定义
 */

/**
 * 应用信息
 */
export class AppInfo {
  static readonly APP_NAME = 'LorrainConstruct'
  static readonly VERSION = '2.0.0'
  static readonly PACKAGE_NAME = 'com.lorrain.construct'
}

/**
 * 画板设置
 */
export class CanvasSettings {
  static readonly DEFAULT_ZOOM = 1.0
  static readonly MIN_ZOOM = 0.1
  static readonly MAX_ZOOM = 10.0
  static readonly GRID_SIZE = 20
}

/**
 * API 配置
 */
export class APIConfig {
  // AI 服务 API 地址（需要替换为实际地址）
  static readonly AI_BASE_URL = 'https://api.example.com'
  static readonly AI_TIMEOUT = 30000
}

/**
 * 存储键
 */
export class StorageKeys {
  static readonly USER_SETTINGS = 'user_settings'
  static readonly CHAT_HISTORY = 'chat_history'
  static readonly GEOMETRY_CACHE = 'geometry_cache'
}

/**
 * 动画配置
 */
export class AnimationConfig {
  static readonly DURATION_SHORT = 200
  static readonly DURATION_NORMAL = 300
  static readonly DURATION_LONG = 500
}

/**
 * 应用常量（兼容旧代码）
 */
export class AppConstants {
  static readonly APP_NAME = AppInfo.APP_NAME
  static readonly VERSION = AppInfo.VERSION
  static readonly DEFAULT_ZOOM_SCALE = CanvasSettings.DEFAULT_ZOOM
  static readonly MIN_ZOOM_SCALE = CanvasSettings.MIN_ZOOM
  static readonly MAX_ZOOM_SCALE = CanvasSettings.MAX_ZOOM
  static readonly GRID_SIZE = CanvasSettings.GRID_SIZE
  static readonly ANIMATION_DURATION = AnimationConfig.DURATION_NORMAL
}
