import type { IAIProvider } from './ai-provider.interface'
import { MockAIProvider } from './mock-ai.provider'
import { aiConfig } from '../../config/index'
import { logger } from '../../utils/index'

/**
 * AI Provider Factory
 * Creates the appropriate AI provider based on configuration
 */
export class AIFactory {
  private static instance: IAIProvider | null = null

  /**
   * Get singleton AI provider instance
   */
  static getProvider(): IAIProvider {
    if (!this.instance) {
      this.instance = this.createProvider()
    }
    return this.instance
  }

  /**
   * Create AI provider based on configuration
   */
  private static createProvider(): IAIProvider {
    const provider = aiConfig.provider

    logger.info(`Creating AI provider: ${provider}`)

    switch (provider) {
      case 'mock':
        return new MockAIProvider()

      case 'openai':
        // Reserved for future implementation
        logger.warn('OpenAI provider not implemented, falling back to mock')
        return new MockAIProvider()

      case 'anthropic':
        // Reserved for future implementation
        logger.warn('Anthropic provider not implemented, falling back to mock')
        return new MockAIProvider()

      default:
        logger.warn(`Unknown provider: ${provider}, falling back to mock`)
        return new MockAIProvider()
    }
  }

  /**
   * Reset the singleton instance (useful for testing)
   */
  static reset(): void {
    this.instance = null
  }
}
