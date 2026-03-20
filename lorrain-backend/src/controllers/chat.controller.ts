import type { Request, Response, NextFunction } from 'express'
import { AIFactory } from '../services/ai/index'
import type { ChatRequest, ChatResponse } from '../models/index'
import { ApiError } from '../middlewares/index'
import { logger } from '../utils/index'

/**
 * Chat Controller
 * Handles chat/conversation requests
 */
export class ChatController {
  /**
   * POST /api/chat
   * Handle chat message and return AI response
   */
  async chat(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { message, history, geometryState } = req.body as ChatRequest

      logger.info('Processing chat message', { messageLength: message?.length })

      if (!message) {
        throw new ApiError(400, 'Message is required')
      }

      // Get AI provider and chat
      const provider = AIFactory.getProvider()
      const result = await provider.chat(message, {
        history,
        geometryState
      })

      const response: ChatResponse = {
        reply: result.reply,
        geometryCommands: result.geometryCommands
      }

      res.json(response)
    } catch (error) {
      next(error)
    }
  }
}

export const chatController = new ChatController()
