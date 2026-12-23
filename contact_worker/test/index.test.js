import test from 'node:test';
import assert from 'node:assert/strict';
import { handleContact } from '../src/index.js';

const origin = 'https://shithi498.github.io';
const endpoint = 'https://relay.example/contact';
const valid = {
  name: '  Alex\r\nExample  ',
  email: 'alex@example.com',
  message: ' Hello\r\nfrom the portfolio. ',
  website: '',
};

function environment({ ipAllowed = true, globalAllowed = true } = {}) {
  return {
    ALLOWED_ORIGINS: origin,
    RESEND_API_KEY: 'test-key',
    MAIL_FROM: 'Portfolio <contact@verified.example>',
    CONTACT_IP_LIMIT: { limit: async () => ({ success: ipAllowed }) },
    CONTACT_GLOBAL_LIMIT: { limit: async () => ({ success: globalAllowed }) },
  };
}

function request(body = valid, options = {}) {
  return new Request(endpoint, {
    method: options.method || 'POST',
    headers: {
      Origin: options.origin || origin,
      'Content-Type': options.contentType || 'application/json',
      'CF-Connecting-IP': '203.0.113.10',
    },
    body: options.method === 'OPTIONS' ? undefined : JSON.stringify(body),
  });
}

test('valid submission sends plain text to the fixed inbox with Reply-To', async () => {
  let payload;
  let authorization;
  const sendFetch = async (url, options) => {
    assert.equal(url, 'https://api.resend.com/emails');
    authorization = options.headers.Authorization;
    payload = JSON.parse(options.body);
    return Response.json({ id: 'mail-id' });
  };
  const response = await handleContact(request(), environment(), sendFetch);
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('Access-Control-Allow-Origin'), origin);
  assert.equal(authorization, 'Bearer test-key');
  assert.deepEqual(payload.to, ['shithi.roysis@gmail.com']);
  assert.equal(payload.reply_to, 'alex@example.com');
  assert.equal(payload.from, 'Portfolio <contact@verified.example>');
  assert.equal(payload.subject, 'Portfolio inquiry from Alex Example');
  assert.match(payload.text, /Hello\nfrom the portfolio\./);
  assert.equal(payload.html, undefined);
});

test('invalid and honeypot submissions do not call the email provider', async () => {
  let calls = 0;
  const sendFetch = async () => {
    calls++;
    return Response.json({ id: 'mail-id' });
  };
  for (const body of [
    { ...valid, name: ' ' },
    { ...valid, email: 'invalid' },
    { ...valid, message: ' ' },
    { ...valid, message: 'x'.repeat(5001) },
    { ...valid, website: 'spam.example' },
  ]) {
    const response = await handleContact(request(body), environment(), sendFetch);
    assert.equal(response.status, 400);
  }
  assert.equal(calls, 0);
});

test('oversized requests, disallowed origins, and rate limits are rejected', async () => {
  const noSend = async () => { throw new Error('should not send'); };
  const oversized = await handleContact(
    request({ ...valid, message: 'x'.repeat(17_000) }), environment(), noSend);
  assert.equal(oversized.status, 413);
  const disallowed = await handleContact(
    request(valid, { origin: 'https://elsewhere.example' }), environment(), noSend);
  assert.equal(disallowed.status, 403);
  const limited = await handleContact(request(), environment({ ipAllowed: false }), noSend);
  assert.equal(limited.status, 429);
  const globallyLimited = await handleContact(request(), environment({ globalAllowed: false }), noSend);
  assert.equal(globallyLimited.status, 429);
});

test('preflight is allowed and provider failure is reported without success', async () => {
  const preflight = await handleContact(
    request(valid, { method: 'OPTIONS' }), environment(), async () => { throw new Error(); });
  assert.equal(preflight.status, 204);
  const failed = await handleContact(
    request(), environment(), async () => Response.json({ error: 'failed' }, { status: 500 }));
  assert.equal(failed.status, 502);
});
