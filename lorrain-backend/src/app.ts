import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import rateLimit from 'express-rate-limit'
import { appConfig } from './config/index'
import routes from './routes/index'
import { errorHandler, notFoundHandler } from './middlewares/index'
import { logger } from './utils/index'

/**
 * Create and configure Express application
 */
export function createApp(): express.Application {
  const app = express()

  // Security middleware
  app.use(helmet())

  // CORS configuration
  app.use(cors({
    origin: appConfig.cors.origin,
    methods: appConfig.cors.methods,
    allowedHeaders: appConfig.cors.allowedHeaders
  }))

  // Rate limiting
  const limiter = rateLimit({
    windowMs: appConfig.rateLimit.windowMs,
    max: appConfig.rateLimit.max,
    message: {
      success: false,
      error: 'Too many requests, please try again later.'
    }
  })
  app.use(limiter)

  // Body parsing
  app.use(express.json({ limit: '10mb' }))
  app.use(express.urlencoded({ extended: true }))

  // Request logging
  app.use((req, _res, next) => {
    logger.info(`${req.method} ${req.path}`)
    next()
  })

  // Routes
  app.use(routes)

  // 404 handler
  app.use(notFoundHandler)

  // Error handler
  app.use(errorHandler)

  return app
}

/**
 * Start the server
 */
export function startServer(): void {
  const app = createApp()
  const port = appConfig.port

  // 监听 0.0.0.0 以允许模拟器通过 10.0.2.2 访问
  app.listen(port, '0.0.0.0', () => {
    logger.info(`Server started on port ${port}`)
    logger.info(`Environment: ${appConfig.nodeEnv}`)
    logger.info(`Listening on 0.0.0.0:${port}`)
    logger.info(`Health check: http://localhost:${port}/health`)
  })
}
