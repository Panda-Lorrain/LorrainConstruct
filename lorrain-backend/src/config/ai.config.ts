export type AIProviderType = 'mock' | 'openai' | 'anthropic'

export interface AIConfig {
  provider: AIProviderType
  apiKey: string
  baseUrl: string
  timeout: number
}

export const aiConfig: AIConfig = {
  provider: (process.env.AI_PROVIDER as AIProviderType) || 'mock',
  apiKey: process.env.AI_API_KEY || '',
  baseUrl: process.env.AI_API_BASE_URL || '',
  timeout: 30000
}
