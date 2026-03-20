import { Router, type Request, type Response } from 'express'
import type { HealthResponse } from '../models/index'
import analyzeRoutes from './analyze.route'
import chatRoutes from './chat.route'
import recognizeRoutes from './recognize.route'

const router = Router()

/**
 * GET /health
 * Health check endpoint
 */
router.get('/health', (_req: Request, res: Response) => {
  const response: HealthResponse = {
    status: 'ok',
    timestamp: new Date().toISOString(),
    version: '1.0.0'
  }
  res.json(response)
})

// API routes
router.use('/api/analyze-image', analyzeRoutes)
router.use('/api/chat', chatRoutes)
router.use('/recognize', recognizeRoutes)

export default router
