import type { MathModel } from './math-model'

/**
 * History message for chat context
 */
export interface HistoryMessage {
  role: 'user' | 'assistant'
  content: string
}

/**
 * Analysis result from image analysis
 */
export interface AnalyzeResult {
  /** Analysis text description */
  text: string
  /** Math model */
  model: MathModel
}

/**
 * Chat result from AI chat
 */
export interface ChatResult {
  /** AI reply text */
  reply: string
  /** GeoGebra commands (optional) */
  geometryCommands?: string[]
}

/**
 * Recognition result from image recognition
 */
export interface RecognitionResult {
  /** Recognized text */
  text: string
  /** GeoGebra commands */
  commands: string[]
  /** Confidence score */
  confidence: number
}

// API Request types

export interface AnalyzeImageRequest {
  image: string
  mode?: 'fast' | 'detailed'
}

export interface ChatRequest {
  message: string
  history?: HistoryMessage[]
  geometryState?: string
}

export interface RecognizeRequest {
  image: string
  output?: 'geogebra' | 'json'
}

// API Response types

export interface ApiResponse<T = unknown> {
  success: boolean
  data?: T
  error?: string
  message?: string
}

export interface AnalyzeImageResponse {
  success: boolean
  text?: string
  model?: MathModel
  error?: string
}

export interface ChatResponse {
  reply: string
  geometryCommands?: string[]
}

export interface RecognizeResponse {
  text: string
  commands: string[]
  confidence: number
}

export interface HealthResponse {
  status: 'ok' | 'error'
  timestamp: string
  version: string
}
