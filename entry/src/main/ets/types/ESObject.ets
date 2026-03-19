/**
 * Generic object type for parsed JSON data
 * Used as a catch-all for dynamically structured objects
 */
export type ESObject = Record<string, string | number | boolean | object | null | (string | number | boolean | object | null)[]>