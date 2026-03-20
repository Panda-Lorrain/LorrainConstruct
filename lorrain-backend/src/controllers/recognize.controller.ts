import type { Request, Response, NextFunction } from 'express'
import { AIFactory } from '../services/ai/index'
import type { RecognizeRequest, RecognizeResponse } from '../models/index'
import { ApiError } from '../middlewares/index'
import { logger } from '../utils/index'

/**
 * Recognize Controller
 * Handles image recognition requests
 */
export class RecognizeController {
  /**
   * POST /recognize
   * Recognize geometry shapes in an image
   */
  async recognize(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { image, output = 'geogebra' } = req.body as RecognizeRequest

      logger.info('Recognizing image', { output })

      if (!image) {
        throw new ApiError(400, 'Image data is required')
      }

      // Get AI provider and recognize
      const provider = AIFactory.getProvider()

      // Check if provider supports recognition
      if (!provider.recognizeImage) {
        // Fallback to analyze for providers without recognition
        const result = await provider.analyzeImage(image, 'fast')
        const response: RecognizeResponse = {
          text: result.text,
          commands: [], // Commands should be extracted from model
          confidence: 0.8
        }
        res.json(response)
        return
      }

      const result = await provider.recognizeImage(image)

      const response: RecognizeResponse = {
        text: result.text,
        commands: result.commands,
        confidence: result.confidence
      }

      res.json(response)
    } catch (error) {
      next(error)
    }
  }
}

export const recognizeController = new RecognizeController()
