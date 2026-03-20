import type { Request, Response, NextFunction } from 'express'
import { AIFactory } from '../services/ai/index'
import type { AnalyzeImageRequest, AnalyzeImageResponse } from '../models/index'
import { ApiError } from '../middlewares/index'
import { logger } from '../utils/index'

/**
 * Analyze Controller
 * Handles image analysis requests
 */
export class AnalyzeController {
  /**
   * POST /api/analyze-image
   * Analyze an image and extract math content
   */
  async analyzeImage(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { image, mode = 'fast' } = req.body as AnalyzeImageRequest

      logger.info('Analyzing image', { mode })

      // Validate image data
      if (!image) {
        throw new ApiError(400, 'Image data is required')
      }

      // Get AI provider and analyze
      const provider = AIFactory.getProvider()
      const result = await provider.analyzeImage(image, mode)

      const response: AnalyzeImageResponse = {
        success: true,
        text: result.text,
        model: result.model
      }

      res.json(response)
    } catch (error) {
      next(error)
    }
  }
}

export const analyzeController = new AnalyzeController()
