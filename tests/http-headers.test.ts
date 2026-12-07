import * as fs from 'fs';
import * as path from 'path';
import { HttpHeadersConfig, HttpClient, loadHeadersConfig, validateHeaders, mergeHeaders } from '../src/http-headers';

// Mock fs module
jest.mock('fs');

describe('HttpHeadersConfig', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('loadHeadersConfig', () => {
    it('loads headers from config file', () => {
      (fs.readFileSync as jest.Mock).mockReturnValue(JSON.stringify({
        headers: {
          'X-Custom-Header': 'my-value',
          'Authorization': 'Bearer token123'
        }
      }));

      const config = loadHeadersConfig('/path/to/config.json');
      expect(config.headers).toEqual({
        'X-Custom-Header': 'my-value',
        'Authorization': 'Bearer token123'
      });
    });

    it('returns empty config for missing file', () => {
      const error = new Error('File not found');
      (error as any).code = 'ENOENT';
      (fs.readFileSync as jest.Mock).mockImplementation(() => { throw error; });

      const config = loadHeadersConfig('/non-existent-path.json');
      expect(config.headers).toEqual({});
    });

    it('throws on invalid JSON', () => {
      (fs.readFileSync as jest.Mock).mockReturnValue('not valid json');

      expect(() => loadHeadersConfig('/path/to/invalid.json')).toThrow('Invalid JSON');
    });

    it('returns empty config when headers key is missing', () => {
      (fs.readFileSync as jest.Mock).mockReturnValue(JSON.stringify({ otherKey: 'value' }));

      const config = loadHeadersConfig('/path/to/config.json');
      expect(config.headers).toEqual({});
    });
  });

  describe('validateHeaders', () => {
    it('accepts valid string headers', () => {
      const result = validateHeaders({ 'X-Test': 'value' });
      expect(result.valid).toBe(true);
      expect(result.errors).toHaveLength(0);
    });

    it('rejects non-string values', () => {
      const result = validateHeaders({ 'X-Test': 123 } as any);
      expect(result.valid).toBe(false);
      expect(result.errors).toContain('Header X-Test must be a string');
    });

    it('rejects empty header names', () => {
      const result = validateHeaders({ '': 'value' });
      expect(result.valid).toBe(false);
      expect(result.errors.length).toBeGreaterThan(0);
    });

    it('rejects headers with invalid characters (newlines)', () => {
      const result = validateHeaders({ 'X-Invalid\nHeader': 'value' });
      expect(result.valid).toBe(false);
    });

    it('rejects header values with newlines', () => {
      const result = validateHeaders({ 'X-Test': 'value\nmalicious' });
      expect(result.valid).toBe(false);
    });

    it('rejects multiple invalid headers', () => {
      const result = validateHeaders({
        'X-Test': 123,
        'X-Another': null
      });
      expect(result.valid).toBe(false);
      expect(result.errors).toHaveLength(2);
    });
  });

  describe('mergeHeaders', () => {
    beforeEach(() => {
      // Reset and set up env vars for each test
      process.env.API_KEY = 'secret123';
      process.env.AUTH_TOKEN = 'bearer-Token';
    });

    afterEach(() => {
      // Clean up env vars
      delete process.env.API_KEY;
      delete process.env.AUTH_TOKEN;
    });

    it('merges config headers with default headers', () => {
      const merged = mergeHeaders(
        { 'X-Custom': 'custom-value' },
        { 'Content-Type': 'application/json' }
      );

      expect(merged['X-Custom']).toBe('custom-value');
      expect(merged['Content-Type']).toBe('application/json');
    });

    it('resolves environment variables in header values', () => {
      const merged = mergeHeaders(
        { 'Authorization': 'Bearer ${API_KEY}' },
        {}
      );

      expect(merged['Authorization']).toBe('Bearer secret123');
    });

    it('handles multiple environment variables', () => {
      const merged = mergeHeaders(
        { 'X-AUTH': '${API_KEY}', 'X-TOKEN': '${AUTH_TOKEN}' },
        {}
      );

      expect(merged['X-AUTH']).toBe('secret123');
      expect(merged['X-TOKEN']).toBe('bearer-Token');
    });

    it('throws on missing env var', () => {
      delete process.env.MISSING_VAR;

      expect(() => mergeHeaders(
        { 'X-Test': '${MISSING_VAR}' },
        {}
      )).toThrow('Environment variable MISSING_VAR not set');
    });

    it('preserves headers without env vars', () => {
      const merged = mergeHeaders(
        { 'X-Static': 'value', 'X-Dynamic': '${API_KEY}' },
        { 'X-Default': 'default' }
      );

      expect(merged['X-Static']).toBe('value');
      expect(merged['X-Dynamic']).toBe('secret123');
      expect(merged['X-Default']).toBe('default');
    });

    it('config headers override default headers', () => {
      const merged = mergeHeaders(
        { 'Content-Type': 'text/plain' },
        { 'Content-Type': 'application/json' }
      );

      expect(merged['Content-Type']).toBe('text/plain');
    });
  });
});

describe('HttpClient', () => {
  describe('constructor', () => {
    it('creates client with base URL only', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const request = await client['prepareRequest'].call({
        baseUrl: 'https://api.example.com',
        defaultHeaders: {}
      }, 'GET', '/test');
      expect(request.url).toBe('https://api.example.com/test');
    });

    it('creates client with default headers', async () => {
      const client = new HttpClient({
        baseUrl: 'https://api.example.com',
        headers: { 'X-API-Key': 'test-key' }
      });
      const request = await client['prepareRequest'].call({
        baseUrl: 'https://api.example.com',
        defaultHeaders: { 'X-API-Key': 'test-key' }
      }, 'GET', '/test');
      expect(request.headers['X-API-Key']).toBe('test-key');
    });
  });

  describe('prepareRequest', () => {
    it('applies configured headers to all requests', async () => {
      const client = new HttpClient({
        baseUrl: 'https://api.example.com',
        headers: { 'X-API-Key': 'test-key' }
      });

      const request = await client.prepareRequest('GET', '/users');
      expect(request.headers['X-API-Key']).toBe('test-key');
    });

    it('overrides config headers with request-specific headers', async () => {
      const client = new HttpClient({
        baseUrl: 'https://api.example.com',
        headers: { 'X-API-Key': 'config-key' }
      });

      const request = await client.prepareRequest('GET', '/users', {
        headers: { 'X-API-Key': 'request-key' }
      });
      expect(request.headers['X-API-Key']).toBe('request-key');
    });

    it('includes default Content-Type for POST with body', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const request = await client.prepareRequest('POST', '/users', {
        body: JSON.stringify({ name: 'test' })
      });
      expect(request.headers['Content-Type']).toBe('application/json');
    });

    it('preserves custom Content-Type', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const request = await client.prepareRequest('POST', '/users', {
        headers: { 'Content-Type': 'text/xml' },
        body: '<xml></xml>'
      });
      expect(request.headers['Content-Type']).toBe('text/xml');
    });

    it('includes body in request', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const body = JSON.stringify({ name: 'test' });
      const request = await client.prepareRequest('POST', '/users', { body });
      expect(request.body).toBe(body);
    });

    it('constructs correct URL from base and path', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const request = await client.prepareRequest('GET', '/api/v1/users');
      expect(request.url).toBe('https://api.example.com/api/v1/users');
    });

    it('handles GET requests without body', async () => {
      const client = new HttpClient({ baseUrl: 'https://api.example.com' });
      const request = await client.prepareRequest('GET', '/users');
      expect(request.body).toBeUndefined();
    });

    it('applies multiple headers', async () => {
      const client = new HttpClient({
        baseUrl: 'https://api.example.com',
        headers: {
          'X-API-Key': 'key',
          'X-Client-Version': '1.0'
        }
      });
      const request = await client.prepareRequest('GET', '/users');
      expect(request.headers['X-API-Key']).toBe('key');
      expect(request.headers['X-Client-Version']).toBe('1.0');
    });
  });
});