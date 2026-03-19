/**
 * 聊天消息气泡组件
 */

import { ChatMessage as ChatMsg } from '../../models/ChatMessage'
import { GeoGebraWeb } from '../geometry/GeoGebraWeb'
import webview from '@ohos.web.webview'

/**
 * 消息气泡组件
 */
@Component
export struct ChatMessageBubble {
  /** 消息数据 */
  @Prop message: ChatMsg = {
    id: '',
    content: '',
    isUser: false,
    timestamp: 0
  }

  /** 是否显示时间 */
  @Prop showTime: boolean = true

  build() {
    Column() {
      // 时间戳
      if (this.showTime) {
        Text(this.formatTime(this.message.timestamp))
          .fontSize(12)
          .fontColor('#9E9E9E')
          .margin({ bottom: 8 })
      }

      // 消息内容
      Row() {
        if (this.message.isUser) {
          Blank()
          this.MessageContent(true)
        } else {
          this.MessageContent(false)
          Blank()
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 12 })
  }

  @Builder MessageContent(isUser: boolean) {
    Column() {
      // 文字内容（如果有）
      if (this.message.content) {
        Text(this.message.content)
          .fontSize(15)
          .lineHeight(22)
          .fontColor(isUser ? '#FFFFFF' : '#020204')
          .padding(12)
          .borderRadius(16)
          .backgroundColor(isUser ? '#4ecca3' : '#F5F5F5')
          .margin({ bottom: this.message.type === 'geometry' ? 8 : 0 })
      }

      // 图片（如果有）
      if (this.message.imageUri) {
        Image(this.message.imageUri)
          .width(200)
          .height(150)
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: 16, topRight: 16, bottomLeft: isUser ? 4 : 16, bottomRight: isUser ? 16 : 4 })
          .margin({ bottom: 8 })
      }

      // 几何画板（如果是几何类型消息）
      if (this.message.type === 'geometry') {
        this.GeometryBoard()
      }

      // 加载状态
      if (this.message.status === 'pending') {
        Row() {
          LoadingProgress()
            .width(12)
            .height(12)
            .color('#9E9E9E')
          Text('发送中...')
            .fontSize(12)
            .fontColor('#9E9E9E')
            .margin({ left: 4 })
        }
        .margin({ top: 4 })
      }

      // 错误状态
      if (this.message.status === 'error') {
        Text('发送失败')
          .fontSize(12)
          .fontColor('#e94560')
          .margin({ top: 4 })
      }
    }
    .alignItems(isUser ? HorizontalAlign.End : HorizontalAlign.Start)
    .constraintSize({ maxWidth: '90%' })
  }

  @Builder GeometryBoard() {
    Stack() {
      Column() {
        GeoGebraWeb({
          config: {
            showToolBar: true,
            showAlgebraInput: false,
            language: 'zh'
          },
          onReady: () => {
            console.info('画板就绪')
          },
          onGeometryChange: (data) => {
            console.info('画板图形变化:', data)
          },
          onError: (error) => {
            console.error('画板错误:', error)
          }
        })
      }
      .width('100%')
      .height(300)
      .backgroundColor('#1a1a2e')
      .borderRadius(12)
      .clip(true)
    }
    .width('100%')
  }

  /**
   * 格式化时间
   */
  private formatTime(timestamp: number): string {
    const date = new Date(timestamp)
    const hours = date.getHours().toString().padStart(2, '0')
    const minutes = date.getMinutes().toString().padStart(2, '0')
    return `${hours}:${minutes}`
  }
}
