import type { AnalyzeResult, ChatResult, RecognitionResult } from '../../models/index'

/**
 * AI Provider interface
 * All AI providers must implement this interface
 */
export interface IAIProvider {
  /**
   * Get provider name
   */
  getName(): string

  /**
   * Analyze image and extract math content
   * @param imageBase64 - Base64 encoded image data
   * @param mode - Analysis mode (fast or detailed)
   */
  analyzeImage(imageBase64: string, mode: 'fast' | 'detailed'): Promise<AnalyzeResult>

  /**
   * Chat with AI
   * @param message - User message
   * @param context - Optional conversation context
   */
  chat(message: string, context?: { history?: Array<{ role: string; content: string }>; geometryState?: string }): Promise<ChatResult>

  /**
   * Recognize image content (optional)
   * @param imageBase64 - Base64 encoded image data
   */
  recognizeImage?(imageBase64: string): Promise<RecognitionResult>
}
