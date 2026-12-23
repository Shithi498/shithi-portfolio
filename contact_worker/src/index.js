const recipient = 'shithi.roysis@gmail.com';
const maxBodyBytes = 16_000;
const emailPattern = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

class PayloadTooLarge extends Error {}

function responseJson(status, payload, origin) {
  return Response.json(payload, {
    status,
    headers: {
      'Access-Control-Allow-Origin': origin,
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type',
      'Cache-Control': 'no-store',
      Vary: 'Origin',
    },
  });
}

async function readLimitedBody(request) {
  const declaredLength = Number(request.headers.get('Content-Length'));
  if (declaredLength > maxBodyBytes) throw new PayloadTooLarge();
  if (!request.body) return '';
  const reader = request.body.getReader();
  const decoder = new TextDecoder('utf-8', { fatal: true });
  let total = 0;
  let text = '';
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > maxBodyBytes) {
      await reader.cancel();
      throw new PayloadTooLarge();
    }
    text += decoder.decode(value, { stream: true });
  }
  return text + decoder.decode();
}

function validateSubmission(data) {
  if (!data || typeof data !== 'object' || Array.isArray(data)) return null;
  if (typeof data.name !== 'string' ||
      typeof data.email !== 'string' ||
      typeof data.message !== 'string' ||
      typeof data.website !== 'string') return null;
  if (data.website.trim()) return null;

  // Only plain-text email is sent. Control characters are removed before use.
  const name = data.name.replace(/[\u0000-\u001f\u007f]+/g, ' ').replace(/\s+/g, ' ').trim();
  const email = data.email.trim();
  const message = data.message
    .replace(/\r\n?/g, '\n')
    .replace(/[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f]/g, '')
    .trim();
  if (!name || name.length > 80 ||
      !emailPattern.test(email) || email.length > 254 ||
      !message || message.length > 5000) return null;
  return { name, email, message };
}

export async function handleContact(request, env, sendFetch = fetch) {
  const url = new URL(request.url);
  if (url.pathname !== '/contact') return Response.json({ error: 'Not found.' }, { status: 404 });

  const origin = request.headers.get('Origin') || '';
  const allowedOrigins = (env.ALLOWED_ORIGINS || '')
    .split(',').map((value) => value.trim()).filter(Boolean);
  if (!origin || !allowedOrigins.includes(origin)) {
    return Response.json({ error: 'Origin not allowed.' }, { status: 403 });
  }
  if (request.method === 'OPTIONS') {
    return new Response(null, {
      status: 204,
      headers: {
        'Access-Control-Allow-Origin': origin,
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type',
        'Access-Control-Max-Age': '600',
        Vary: 'Origin',
      },
    });
  }
  if (request.method !== 'POST') return responseJson(405, { error: 'Method not allowed.' }, origin);
  if (!request.headers.get('Content-Type')?.toLowerCase().startsWith('application/json')) {
    return responseJson(415, { error: 'JSON required.' }, origin);
  }
  if (!env.RESEND_API_KEY || !env.MAIL_FROM ||
      !env.CONTACT_IP_LIMIT || !env.CONTACT_GLOBAL_LIMIT) {
    return responseJson(503, { error: 'Message service unavailable.' }, origin);
  }

  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  const [ipLimit, globalLimit] = await Promise.all([
    env.CONTACT_IP_LIMIT.limit({ key: ip }),
    env.CONTACT_GLOBAL_LIMIT.limit({ key: 'contact' }),
  ]);
  if (!ipLimit.success || !globalLimit.success) {
    return responseJson(429, { error: 'Please try again later.' }, origin);
  }

  let submission;
  try {
    submission = validateSubmission(JSON.parse(await readLimitedBody(request)));
  } catch (error) {
    const status = error instanceof PayloadTooLarge ? 413 : 400;
    return responseJson(status, { error: 'Invalid submission.' }, origin);
  }
  if (!submission) return responseJson(400, { error: 'Invalid submission.' }, origin);

  const providerResponse = await sendFetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${env.RESEND_API_KEY}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      from: env.MAIL_FROM,
      to: [recipient],
      reply_to: submission.email,
      subject: `Portfolio inquiry from ${submission.name}`,
      text: `Name: ${submission.name}\nEmail: ${submission.email}\n\nMessage:\n${submission.message}`,
    }),
  }).catch(() => null);
  if (!providerResponse?.ok) {
    return responseJson(502, { error: 'Message could not be delivered.' }, origin);
  }
  const providerResult = await providerResponse.json().catch(() => null);
  if (!providerResult || typeof providerResult.id !== 'string') {
    return responseJson(502, { error: 'Message could not be confirmed.' }, origin);
  }
  return responseJson(200, { ok: true }, origin);
}

export default {
  fetch(request, env) {
    return handleContact(request, env);
  },
};
