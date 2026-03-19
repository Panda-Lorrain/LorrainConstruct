/**
 * 聊天消息模型
 */

export interface ChatMessage {
  /** 消息唯一ID */
  id: string

  /** 消息内容 */
  content: string

  /** 是否为用户消息 */
  isUser: boolean

  /** 时间戳 */
  timestamp: number

  /** 附带的图片URI（可选） */
  imageUri?: string

  /** AI 生成的 GeoGebra 命令（可选） */
  geometryCommands?: string[]

  /** 消息状态 */
  status?: 'pending' | 'sent' | 'error'

  /** 消息类型：普通文本或包含几何画板 */
  type?: 'text' | 'geometry'
}

/**
 * 创建用户消息
 */
export function createUserMessage(content: string, imageUri?: string): ChatMessage {
  return {
    id: generateId(),
    content,
    isUser: true,
    timestamp: Date.now(),
    imageUri,
    status: 'sent',
    type: 'text'
  }
}

/**
 * 创建 AI 消息
 */
export function createAIMessage(content: string, geometryCommands?: string[]): ChatMessage {
  return {
    id: generateId(),
    content,
    isUser: false,
    timestamp: Date.now(),
    geometryCommands,
    status: 'sent',
    type: geometryCommands ? 'geometry' : 'text'
  }
}

/**
 * 创建几何画板消息
 */
export function createGeometryMessage(content?: string, geometryCommands?: string[]): ChatMessage {
  return {
    id: generateId(),
    content: content || '画板',
    isUser: false,
    timestamp: Date.now(),
    geometryCommands,
    status: 'sent',
    type: 'geometry'
  }
}

/**
 * 生成唯一ID
 */
function generateId(): string {
  return `msg_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
}
