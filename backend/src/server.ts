import Fastify from 'fastify';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import { env, allowedOrigins } from './config/env.js';

const app = Fastify({
  logger: {
    level: env.NODE_ENV === 'production' ? 'info' : 'debug',
    redact: ['req.headers.authorization', 'req.headers.cookie', '*.apiKey', '*.token', '*.password'],
  },
  bodyLimit: 10 * 1024 * 1024,
  trustProxy: env.NODE_ENV === 'production',
});

await app.register(helmet);
await app.register(cors, {
  origin: (origin, callback) => {
    // Native mobile clients may not send an Origin header.
    if (!origin || allowedOrigins.includes(origin)) return callback(null, true);
    return callback(new Error('Origin not allowed'), false);
  },
  credentials: true,
});
await app.register(rateLimit, {
  max: env.NODE_ENV === 'production' ? 60 : 300,
  timeWindow: '1 minute',
});

app.get('/health', async () => ({
  status: 'ok',
  service: 'kumar-edit-api',
  timestamp: new Date().toISOString(),
}));

app.get('/v1/health', async () => ({
  status: 'ok',
  apiVersion: 'v1',
}));

app.setNotFoundHandler((request, reply) => {
  return reply.code(404).send({
    error: 'NOT_FOUND',
    message: 'The requested API route does not exist.',
    requestId: request.id,
  });
});

app.setErrorHandler((error, request, reply) => {
  // Fastify's error-handler value is treated as unknown under strict TypeScript.
  const safeError = error instanceof Error ? error : new Error(String(error));
  const reportedStatus = (safeError as Error & { statusCode?: number }).statusCode;
  const statusCode =
    typeof reportedStatus === 'number' && reportedStatus >= 400 ? reportedStatus : 500;

  request.log.error({ err: safeError }, 'Request failed');
  return reply.code(statusCode).send({
    error: statusCode >= 500 ? 'INTERNAL_SERVER_ERROR' : 'REQUEST_ERROR',
    message: statusCode >= 500 ? 'An unexpected server error occurred.' : safeError.message,
    requestId: request.id,
  });
});

try {
  await app.listen({ host: env.HOST, port: env.PORT });
} catch (error) {
  app.log.error(error);
  process.exit(1);
}
