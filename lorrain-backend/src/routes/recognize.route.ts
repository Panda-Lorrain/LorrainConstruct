import { Router } from 'express'
import { recognizeController } from '../controllers/recognize.controller'
import { validate } from '../middlewares/index'
import { recognizeSchema } from '../utils/index'

const router = Router()

/**
 * POST /recognize
 * Recognize geometry shapes in an image
 */
router.post('/', validate(recognizeSchema), recognizeController.recognize.bind(recognizeController))

export default router
