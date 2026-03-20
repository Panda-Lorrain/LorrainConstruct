import Joi from 'joi'

export const analyzeImageSchema = Joi.object({
  image: Joi.string().required(),
  mode: Joi.string().valid('fast', 'detailed').default('fast')
})

export const chatSchema = Joi.object({
  message: Joi.string().required().max(4000),
  history: Joi.array().items(
    Joi.object({
      role: Joi.string().valid('user', 'assistant').required(),
      content: Joi.string().required()
    })
  ).optional(),
  geometryState: Joi.string().optional()
})

export const recognizeSchema = Joi.object({
  image: Joi.string().required(),
  output: Joi.string().valid('geogebra', 'json').default('geogebra')
})
