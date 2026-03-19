/**
 * 图片服务
 * 提供图片选择、Base64 转换和压缩功能
 */

import { picker } from '@kit.CoreFileKit'
import { image } from '@kit.ImageKit'
import { fileIo as fs } from '@kit.CoreFileKit'
import { util } from '@kit.ArkTS'

/**
 * 图片服务类
 */
export class ImageService {
  /**
   * 选择图片（相册）
   *
   * @returns 图片 URI
   */
  static async selectImage(): Promise<string> {
    const photoSelectOptions = new picker.PhotoSelectOptions()
    photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE
    photoSelectOptions.maxSelectNumber = 1

    const photoPicker = new picker.PhotoViewPicker()
    const result = await photoPicker.select(photoSelectOptions)

    if (result.photoUris.length > 0) {
      return result.photoUris[0]
    }
    throw new Error('未选择图片')
  }

  /**
   * 图片转 Base64
   *
   * @param uri - 图片 URI 或 Base64 字符串
   * @returns Base64 编码的图片（带 data URI 前缀）
   */
  static async imageToBase64(uri: string): Promise<string> {
    // 如果已经是 Base64 格式，直接返回
    if (uri.startsWith('data:')) {
      return uri
    }

    const file = fs.openSync(uri, fs.OpenMode.READ_ONLY)
    try {
      const stat = await fs.stat(uri)
      const buffer = new ArrayBuffer(stat.size)
      await fs.read(file.fd, buffer)

      const uint8Array: Uint8Array = new Uint8Array(buffer)
      const base64Helper: util.Base64Helper = new util.Base64Helper()
      const base64: string = base64Helper.encodeToStringSync(uint8Array)
      return `data:image/jpeg;base64,${base64}`
    } finally {
      fs.closeSync(file)
    }
  }

  /**
   * 压缩图片
   *
   * @param uri - 图片 URI
   * @param quality - 压缩质量 (0-100)，默认 80
   * @returns 压缩后的图片 URI
   */
  static async compressImage(uri: string, quality: number = 80): Promise<string> {
    const imageSource = image.createImageSource(uri)
    const pixelMap = await imageSource.createPixelMap()

    const packOpts: image.PackingOption = {
      format: 'image/jpeg',
      quality: quality
    }

    // 使用 ImagePacker 打包图片
    const imagePackerApi = image.createImagePacker()
    const packData: ArrayBuffer = await imagePackerApi.packing(pixelMap, packOpts)

    // 生成临时文件路径并写入
    const tempPath = `${uri}.tmp.jpg`
    const tempFile = fs.openSync(tempPath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY)
    try {
      await fs.write(tempFile.fd, packData)
    } finally {
      fs.closeSync(tempFile)
    }

    return tempPath
  }

  /**
   * 选择并压缩图片
   *
   * @param quality - 压缩质量 (0-100)，默认 80
   * @returns 压缩后的图片 URI
   */
  static async selectAndCompress(quality: number = 80): Promise<string> {
    const uri = await ImageService.selectImage()
    return await ImageService.compressImage(uri, quality)
  }
}
