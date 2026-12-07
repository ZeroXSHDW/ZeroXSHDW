export interface HttpHeadersConfig {
  headers: Record<string, string>;
}

export interface ValidationResult {
  valid: boolean;
  errors: string[];
}

/**
 * Load headers configuration from a JSON file.
 * @param path - Path to the JSON config file
 * @returns HttpHeadersConfig object with headers, or empty config if file not found
 * @throws Error if JSON is invalid
 */
export function loadHeadersConfig(path: string): HttpHeadersConfig {
  try {
    const fs = require('fs');
    const content = fs.readFileSync(path, 'utf-8');
    const parsed = JSON.parse(content);
    return { headers: parsed.headers || {} };
  } catch (e: any) {
    if (e.code === 'ENOENT') return { headers: {} };
    if (e instanceof SyntaxError) throw new Error('Invalid JSON');
    throw new Error(e.message || 'Failed to load headers config');
  }
}

/**
 * Validate HTTP headers configuration.
 * @param headers - Headers to validate (key-value pairs)
 * @returns ValidationResult with validity status and error messages
 */
export function validateHeaders(headers: Record<string, unknown>): ValidationResult {
  const errors: string[] = [];

  for (const [key, value] of Object.entries(headers)) {
    if (!key || key.trim() === '') {
      errors.push('Header name cannot be empty');
    }
    if (typeof value !== 'string') {
      errors.push(`Header ${key} must be a string`);
    }
    if (typeof value === 'string' && /[\r\n]/.test(value)) {
      errors.push(`Header ${key} contains invalid characters`);
    }
    if (typeof key === 'string' && /[\r\n]/.test(key)) {
      errors.push(`Header ${key} contains invalid characters`);
    }
  }

  return { valid: errors.length === 0, errors };
}

/**
 * Merge config headers with default/environment variable headers.
 * Environment variables are referenced as ${VAR_NAME} in config header values.
 * Request-specific headers override config headers.
 *
 * @param configHeaders - Headers from configuration file
 * @param defaultHeaders - Default headers to merge with
 * @returns Merged headers object with env vars resolved
 * @throws Error if referenced environment variable is not set
 */
export function mergeHeaders(
  configHeaders: Record<string, string>,
  defaultHeaders: Record<string, string>
): Record<string, string> {
  const merged = { ...defaultHeaders };

  for (const [key, value] of Object.entries(configHeaders)) {
    let resolvedValue = value;
    const envMatches = value.match(/\$\{(\w+)\}/g);

    if (envMatches) {
      for (const match of envMatches) {
        const envVar = match.slice(2, -1);
        if (!process.env[envVar]) {
          throw new Error(`Environment variable ${envVar} not set`);
        }
        resolvedValue = resolvedValue.replace(match, process.env[envVar]!);
      }
    }
    merged[key] = resolvedValue;
  }

  return merged;
}

/**
 * HTTP Client that applies configured headers to all requests.
 * Supports base URL, default headers, and per-request header overrides.
 */
export class HttpClient {
  private baseUrl: string;
  private defaultHeaders: Record<string, string>;

  /**
   * Create a new HttpClient instance.
   * @param options - Object with baseUrl and optional default headers
   */
  constructor(options: { baseUrl: string; headers?: Record<string, string> }) {
    this.baseUrl = options.baseUrl;
    this.defaultHeaders = options.headers || {};
  }

  /**
   * Prepare an HTTP request with headers applied.
   * Config headers are applied first, then overridden by request-specific headers.
   *
   * @param method - HTTP method (GET, POST, PUT, DELETE, etc.)
   * @param path - Request path relative to baseUrl
   * @param options - Optional headers and/or body
   * @returns Request object with headers, URL, method, and body
   */
  async prepareRequest(
    method: string,
    path: string,
    options: { headers?: Record<string, string>; body?: string } = {}
  ): Promise<{
    url: string;
    method: string;
    headers: Record<string, string>;
    body?: string;
  }> {
    // Start with default headers, then apply config headers
    const headers = { ...this.defaultHeaders };

    // Apply request-specific headers (overrides config defaults)
    if (options.headers) {
      for (const [key, value] of Object.entries(options.headers)) {
        headers[key] = value;
      }
    }

    // Set Content-Type for JSON bodies if not already set
    if (options.body && !headers['Content-Type']) {
      headers['Content-Type'] = 'application/json';
    }

    return {
      url: `${this.baseUrl}${path}`,
      method,
      headers,
      body: options.body,
    };
  }
}