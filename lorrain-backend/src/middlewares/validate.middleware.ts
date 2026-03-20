import type { Request, Response, NextFunction } from 'express'
import type { Schema } from 'joi'
import { ApiError } from './error.middleware'

/**
 * Validation middleware factory
 * Creates middleware that validates request body against a Joi schema
 */
export function validate(schema: Schema) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const { error, value } = schema.validate(req.body, {
      abortEarly: false,
      stripUnknown: true
    })

    if (error) {
      const messages = error.details.map(detail => detail.message).join('; ')
      next(new ApiError(400, `Validation Error: ${messages}`))
      return
    }

    // Replace body with validated value
    req.body = value
    next()
  }
}

/**
 * Validate request params
 */
export function validateParams(schema: Schema) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const { error, value } = schema.validate(req.params, {
      abortEarly: false,
      stripUnknown: true
    })

    if (error) {
      const messages = error.details.map(detail => detail.message).join('; ')
      next(new ApiError(400, `Validation Error: ${messages}`))
      return
    }

    req.params = value
    next()
  }
}

/**
 * Validate request query
 */
export function validateQuery(schema: Schema) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const { error, value } = schema.validate(req.query, {
      abortEarly: false,
      stripUnknown: true
    })

    if (error) {
      const messages = error.details.map(detail => detail.message).join('; ')
      next(new ApiError(400, `Validation Error: ${messages}`))
      return
    }

    req.query = value
    next()
  }
}
