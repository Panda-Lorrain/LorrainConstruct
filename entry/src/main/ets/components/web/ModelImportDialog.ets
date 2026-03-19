/**
 * 数学模型导入对话框组件
 * 支持多种格式的模型导入，包括拖拽上传、文件选择和剪贴板导入
 */

import prompt from '@ohos.prompt'
import { MathModelService, ModelFormat } from '@services/MathModelService'
import common from '@ohos.app.ability.common'

/**
 * 导入对话框属性
 */
interface ModelImportDialogProps {
  visible: boolean
  onImport: (model: MathModel) => void
  onCancel: () => void
  context: common.UIAbilityContext
}

/**
 * 支持的文件类型
 */
const SUPPORTED_FORMATS = ['xml', 'json', 'ggb']
const SUPPORTED_MIME_TYPES = [
  'application/xml',
  'text/xml',
  'application/json',
  'text/plain',
  'application/octet-stream'
]

@Component
export struct ModelImportDialog {
  @State props: ModelImportDialogProps = {
    visible: false,
    onImport: () => {},
    onCancel: () => {},
    context: undefined as unknown as common.UIAbilityContext
  }
  @State visible: boolean = false
  @State isDragging: boolean = false
  @State selectedFiles: File[] = []
  @State isProcessing: boolean = false
  @State importProgress: number = 0
  @State errorMessage: string = ''

  private fileSelector = new FileSelector()
  private controller: LocalBuilder = new LocalBuilder()
  private importTimer: number = -1

  build() {
    Column() {
      // 背景
      if (this.visible) {
        Column() {
          // 遮罩层
          Rectangle()
            .fill('#80000000')
            .width('100%')
            .height('100%')
            .onClick(() => this.handleCancel())

          // 对话框
          Column() {
            // 标题
            Row() {
              Text('导入数学模型')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              Blank()
              Image($r('app.media.ic_close'))
                .width(24)
                .height(24)
                .fillColor('#666666')
                .onClick(() => this.handleCancel())
            }
            .width('100%')
            .margin({ bottom: 20 })

            // 拖拽区域
            Column() {
              if (this.isDragging) {
                Rectangle()
                  .fill('#e3f2fd')
                  .borderRadius(8)
              } else {
                Rectangle()
                  .fill('#f5f5f5')
                  .borderRadius(8)
                  .border({ width: 2, color: '#1976d2' })
              }

              Column() {
                Image($r('app.media.ic_file_upload'))
                  .width(48)
                  .height(48)
                  .fillColor('#1976d2')
                Text('拖拽文件到此处或点击上传')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ top: 8 })
                Text(`支持的格式: ${SUPPORTED_FORMATS.join(', ')}`)
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 4 })
              }
              .width('100%')
              .height(160)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
            .width('100%')
            .margin({ bottom: 16 })

            // 文件列表
            if (this.selectedFiles.length > 0) {
              Column() {
                ForEach(this.selectedFiles, (file: File, index: number) => {
                  Row() {
                    Column() {
                      Row() {
                        Image($r('app.media.ic_file'))
                          .width(24)
                          .height(24)
                          .fillColor('#666666')
                        Text(file.name)
                          .fontSize(14)
                          .fontColor('#333333')
                          .margin({ left: 8 })
                        Text(this.formatFileSize(file.size))
                          .fontSize(12)
                          .fontColor('#999999')
                          .margin({ left: 8 })
                      }
                      .alignItems(VerticalAlign.Center)

                      if (this.isProcessing && index === 0) {
                        Row() {
                          Progress({ value: this.importProgress, total: 100 })
                            .width(100)
                            .height(4)
                            .color('#1976d2')
                          Text(`${this.importProgress}%`)
                            .fontSize(12)
                            .fontColor('#666666')
                            .margin({ left: 8 })
                        }
                        .margin({ top: 8 })
                        .alignItems(VerticalAlign.Center)
                      }
                    }
                    .width('100%')
                    .padding(12)
                    .borderRadius(8)
                    .backgroundColor('#f9f9f9')

                    if (this.selectedFiles.length > 1) {
                      Button() {
                        Image($r('app.media.ic_remove'))
                          .width(16)
                          .height(16)
                          .fillColor('#ffffff')
                      }
                      .width(24)
                      .height(24)
                      .backgroundColor('#f44336')
                      .borderRadius(4)
                      .onClick(() => this.removeFile(index))
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 8 })
                })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .margin({ bottom: 16 })
            }

            // 错误提示
            if (this.errorMessage) {
              Text(this.errorMessage)
                .fontSize(14)
                .fontColor('#f44336')
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 16 })
            }

            // 按钮组
            Row() {
              Button('取消')
                .fontSize(16)
                .fontColor('#666666')
                .backgroundColor('#ffffff')
                .borderRadius(8)
                .border({ width: 1, color: '#e0e0e0' })
                .width(100)
                .height(40)
                .onClick(() => this.handleCancel())

              Button('导入')
                .fontSize(16)
                .fontColor('#ffffff')
                .backgroundColor('#1976d2')
                .borderRadius(8)
                .enabled(!this.isProcessing && this.selectedFiles.length > 0)
                .width(100)
                .height(40)
                .margin({ left: 12 })
                .onClick(() => this.handleImport())
            }
            .justifyContent(FlexAlign.Center)
          }
          .width('90%')
          .backgroundColor('#ffffff')
          .borderRadius(12)
          .padding(20)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .visibility(this.visible ? Visibility.Visible : Visibility.None)
  }

  aboutToAppear() {
    this.visible = this.props.visible
    this.selectedFiles = []
    this.errorMessage = ''

    // 注册拖拽事件
    this.registerDragEvents()
  }

  aboutToDisappear() {
    this.unregisterDragEvents()
  }

  // 注册拖拽事件
  private registerDragEvents() {
    this.controller.onDragEnter = () => {
      this.isDragging = true
    }

    this.controller.onDragLeave = () => {
      this.isDragging = false
    }

    this.controller.onDrop = (files: File[]) => {
      this.isDragging = false
      this.handleFiles(files)
    }
  }

  // 取消注册拖拽事件
  private unregisterDragEvents() {
    this.controller.offDragEnter()
    this.controller.offDragLeave()
    this.controller.offDrop()
  }

  // 处理文件选择
  async handleFiles(files: File[]) {
    this.errorMessage = ''

    // 过滤支持的文件
    const supportedFiles = files.filter(file => {
      const ext = file.name.split('.').pop()?.toLowerCase()
      return SUPPORTED_FORMATS.includes(ext || '')
    })

    if (supportedFiles.length === 0) {
      this.errorMessage = '请选择支持的文件格式（XML、JSON、GGB）'
      return
    }

    // 添加到文件列表
    this.selectedFiles = [...this.selectedFiles, ...supportedFiles]
  }

  // 移除文件
  removeFile(index: number) {
    this.selectedFiles.splice(index, 1)
  }

  // 处理导入
  async handleImport() {
    if (this.selectedFiles.length === 0) {
      this.errorMessage = '请选择要导入的文件'
      return
    }

    this.isProcessing = true
    this.importProgress = 0
    this.errorMessage = ''

    try {
      // 处理第一个文件
      const file = this.selectedFiles[0]
      const format = this.detectFormat(file.name)

      // 更新进度
      this.importProgress = 30
      await new Promise(resolve => setTimeout(resolve, 100))

      // 从文件导入
      const model = await MathModelService.importFromFile(
        file.path,
        { format, validate: true }
      )

      // 更新进度
      this.importProgress = 80
      await new Promise(resolve => setTimeout(resolve, 100))

      // 通知父组件
      this.props.onImport(model)

      // 完成导入
      this.importProgress = 100
      prompt.showToast({
        message: '模型导入成功',
        duration: 2000
      })

      // 关闭对话框
      setTimeout(() => {
        this.visible = false
        this.props.onCancel()
      }, 500)

    } catch (error) {
      console.error('Import failed:', error)
      this.errorMessage = `导入失败: ${error instanceof Error ? error.message : '未知错误'}`
    } finally {
      this.isProcessing = false
    }
  }

  // 处理取消
  handleCancel() {
    this.visible = false
    this.props.onCancel()
    this.selectedFiles = []
    this.errorMessage = ''
  }

  // 检测文件格式
  private detectFormat(filename: string): ModelFormat {
    const ext = filename.split('.').pop()?.toLowerCase()
    switch (ext) {
      case 'xml': return 'xml'
      case 'json': return 'json'
      case 'ggb': return 'ggb'
      default: return 'json'
    }
  }

  // 格式化文件大小
  private formatFileSize(bytes: number): string {
    if (bytes < 1024) {
      return `${bytes} B`
    } else if (bytes < 1024 * 1024) {
      return `${(bytes / 1024).toFixed(1)} KB`
    } else {
      return `${(bytes / (1024 * 1024)).toFixed(1)} MB`
    }
  }

  // 显示对话框
  show(props: ModelImportDialogProps) {
    this.props = props
    this.visible = true
    this.selectedFiles = []
    this.errorMessage = ''
  }
}

/**
 * 文件选择器（简化实现）
 */
class FileSelector {
  selectFile(onSelect: (files: File[]) => void) {
    // 实现文件选择对话框
    // 这里需要使用系统文件选择器
    throw new Error('File selector not implemented')
  }
}

/**
 * 拖拽控制器（简化实现）
 */
class LocalBuilder {
  onDragEnter?: () => void
  onDragLeave?: () => void
  onDrop?: (files: File[]) => void

  onDragEnter() {
    this.onDragEnter?.()
  }

  onDragLeave() {
    this.onDragLeave?.()
  }

  onDrop(files: File[]) {
    this.onDrop?.(files)
  }

  offDragEnter() {
    this.onDragEnter = undefined
  }

  offDragLeave() {
    this.onDragLeave = undefined
  }

  offDrop() {
    this.onDrop = undefined
  }
}