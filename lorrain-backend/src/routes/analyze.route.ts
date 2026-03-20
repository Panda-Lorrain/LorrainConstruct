import { Router } from 'express'
import { analyzeController } from '../controllers/analyze.controller'
import { validate } from '../middlewares/index'
import { analyzeImageSchema } from '../utils/index'

const router = Router()

/**
 * POST /api/analyze-image
 * Analyze an image and extract math content
 */
router.post('/', validate(analyzeImageSchema), analyzeController.analyzeImage.bind(analyzeController))

export default router
