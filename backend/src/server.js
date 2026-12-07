import { createServer } from 'node:http';
import { mkdir, readFile, rename, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const dataDirectory = process.env.DATA_DIR ?? join(here, '..', 'data');
const plansPath = join(dataDirectory, 'plans.json');
const port = Number(process.env.PORT ?? 3000);

const events = [
  {
    id: 'event-1',
    title: 'Open-air film night',
    category: 'Film',
    venue: 'Town Hall Gardens',
    startsAt: '2026-12-12T18:00:00.000Z',
    description: 'A relaxed evening screening under the open sky.',
  },
  {
    id: 'event-2',
    title: 'Weekend makers market',
    category: 'Community',
    venue: 'Riverside Market',
    startsAt: '2026-12-13T10:00:00.000Z',
    description: 'Browse local crafts, food stalls, and live music.',
  },
  {
    id: 'event-3',
    title: 'Acoustic music session',
    category: 'Music',
    venue: 'The Courtyard',
    startsAt: '2026-12-16T19:00:00.000Z',
    description: 'Local artists perform an intimate acoustic set.',
  },
];

async function readPlans() {
  try {
    return JSON.parse(await readFile(plansPath, 'utf8'));
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
    await mkdir(dataDirectory, { recursive: true });
    await writeFile(plansPath, '[]\n', 'utf8');
    return [];
  }
}

async function writePlans(plans) {
  await mkdir(dataDirectory, { recursive: true });
  const temporaryPath = `${plansPath}.tmp`;
  await writeFile(temporaryPath, `${JSON.stringify(plans, null, 2)}\n`, 'utf8');
  await rename(temporaryPath, plansPath);
}

function send(response, status, payload) {
  response.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'access-control-allow-origin': '*',
    'access-control-allow-methods': 'GET,POST,PUT,DELETE,OPTIONS',
    'access-control-allow-headers': 'content-type',
  });
  response.end(JSON.stringify(payload));
}

async function readJson(request) {
  let body = '';
  for await (const chunk of request) {
    body += chunk;
    if (body.length > 64 * 1024) throw Object.assign(new Error('Request body is too large.'), { status: 413 });
  }
  try {
    return JSON.parse(body || '{}');
  } catch {
    throw Object.assign(new Error('Request body must be valid JSON.'), { status: 400 });
  }
}

function validatePlan(input) {
  const title = typeof input.title === 'string' ? input.title.trim() : '';
  const venue = typeof input.venue === 'string' ? input.venue.trim() : '';
  const startsAt = typeof input.startsAt === 'string' ? input.startsAt : '';
  const dateIsValid = startsAt.length > 0 && !Number.isNaN(Date.parse(startsAt));

  if (!title || title.length > 80) return 'Plan name must contain 1 to 80 characters.';
  if (!venue || venue.length > 120) return 'Place must contain 1 to 120 characters.';
  if (!dateIsValid) return 'A valid startsAt date is required.';
  return null;
}

async function handle(request, response) {
  if (request.method === 'OPTIONS') {
    response.writeHead(204, {
      'access-control-allow-origin': '*',
      'access-control-allow-methods': 'GET,POST,PUT,DELETE,OPTIONS',
      'access-control-allow-headers': 'content-type',
    });
    response.end();
    return;
  }

  const url = new URL(request.url, `http://${request.headers.host ?? 'localhost'}`);
  const parts = url.pathname.split('/').filter(Boolean);
  if (parts[0] !== 'api') return send(response, 404, { error: 'Route not found.' });

  if (parts.length === 2 && parts[1] === 'health' && request.method === 'GET') {
    return send(response, 200, { status: 'ok' });
  }
  if (parts.length === 2 && parts[1] === 'events' && request.method === 'GET') {
    return send(response, 200, { data: events });
  }
  if (parts.length === 2 && parts[1] === 'plans' && request.method === 'GET') {
    return send(response, 200, { data: await readPlans() });
  }

  if (parts.length === 2 && parts[1] === 'plans' && request.method === 'POST') {
    const input = await readJson(request);
    const validationError = validatePlan(input);
    if (validationError) return send(response, 422, { error: validationError });
    if (typeof input.id !== 'string' || input.id.length === 0) {
      return send(response, 422, { error: 'A client-generated id is required.' });
    }

    const plans = await readPlans();
    const existing = plans.find((plan) => plan.id === input.id);
    const saved = {
      id: input.id,
      title: input.title.trim(),
      venue: input.venue.trim(),
      startsAt: new Date(input.startsAt).toISOString(),
      eventId: typeof input.eventId === 'string' ? input.eventId : null,
      updatedAt: new Date().toISOString(),
    };
    if (existing) {
      plans[plans.indexOf(existing)] = saved;
    } else {
      plans.push(saved);
    }
    await writePlans(plans);
    return send(response, existing ? 200 : 201, { data: saved });
  }

  if (parts.length === 3 && parts[1] === 'plans' && request.method === 'PUT') {
    const input = await readJson(request);
    const validationError = validatePlan(input);
    if (validationError) return send(response, 422, { error: validationError });
    const plans = await readPlans();
    const index = plans.findIndex((plan) => plan.id === parts[2]);
    if (index === -1) return send(response, 404, { error: 'Plan not found.' });
    const saved = {
      id: parts[2],
      title: input.title.trim(),
      venue: input.venue.trim(),
      startsAt: new Date(input.startsAt).toISOString(),
      eventId: typeof input.eventId === 'string' ? input.eventId : null,
      updatedAt: new Date().toISOString(),
    };
    plans[index] = saved;
    await writePlans(plans);
    return send(response, 200, { data: saved });
  }

  if (parts.length === 3 && parts[1] === 'plans' && request.method === 'DELETE') {
    const plans = await readPlans();
    const remaining = plans.filter((plan) => plan.id !== parts[2]);
    if (remaining.length === plans.length) return send(response, 404, { error: 'Plan not found.' });
    await writePlans(remaining);
    return send(response, 200, { data: { id: parts[2], deleted: true } });
  }

  return send(response, 404, { error: 'Route not found.' });
}

createServer((request, response) => {
  handle(request, response).catch((error) => {
    send(response, error.status ?? 500, { error: error.message ?? 'Unexpected server error.' });
  });
}).listen(port, '0.0.0.0', () => {
  console.log(`Gather API listening on http://0.0.0.0:${port}`);
});
