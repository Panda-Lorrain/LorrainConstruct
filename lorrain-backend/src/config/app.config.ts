import dotenv from 'dotenv'

dotenv.config()

export interface AppConfig {
  port: number
  nodeEnv: 'development' | 'production' | 'test'
  cors: {
    origin: string | string[]
    methods: string[]
    allowedHeaders: string[]
  }
  rateLimit: {
    windowMs: number
    max: number
  }
}

export const appConfig: AppConfig = {
  port: parseInt(process.env.PORT || '8080', 10),
  nodeEnv: (process.env.NODE_ENV as AppConfig['nodeEnv']) || 'development',
  cors: {
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization']
  },
  rateLimit: {
    windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000', 10),
    max: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '100', 10)
  }
}
