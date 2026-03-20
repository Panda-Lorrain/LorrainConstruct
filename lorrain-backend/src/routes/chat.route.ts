import { Router } from 'express'
import { chatController } from '../controllers/chat.controller'
import { validate } from '../middlewares/index'
import { chatSchema } from '../utils/index'

const router = Router()

/**
 * POST /api/chat
 * Handle chat message and return AI response
 */
router.post('/', validate(chatSchema), chatController.chat.bind(chatController))

export default router
