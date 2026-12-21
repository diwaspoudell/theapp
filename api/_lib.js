// Shared backend helpers. Zero dependencies: Node fetch only.
//
// Storage: if DATABASE_URL is set, bookings persist in Neon Postgres via its
// SQL-over-HTTP endpoint (no driver needed). Otherwise an in-memory Map —
// DEMO ONLY: Vercel serverless instances are ephemeral, so bookings vanish on
// cold start and are not shared between instances. Set DATABASE_URL for real use.
import { randomUUID } from 'node:crypto';

const memory = globalThis.__theappBookings ??= new Map();
let tableReady = false;

async function neon(query, params = []) {
  const url = process.env.DATABASE_URL;
  const host = new URL(url).hostname;
  const res = await fetch(`https://${host}/sql`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Neon-Connection-String': url },
    body: JSON.stringify({ query, params }),
  });
  if (!res.ok) throw new Error(`Neon ${res.status}: ${await res.text()}`);
  return (await res.json()).rows;
}

async function ensureTable() {
  if (tableReady) return;
  await neon(`CREATE TABLE IF NOT EXISTS bookings (
    id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT NOT NULL,
    service TEXT NOT NULL, window_label TEXT NOT NULL, source TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now())`);
  tableReady = true;
}

const rowToBooking = (r) => ({
  id: r.id, name: r.name, phone: r.phone, service: r.service,
  window: r.window_label, source: r.source, status: r.status,
  createdAt: r.created_at,
});

export async function createBooking({ name, phone, service, window, source }) {
  const booking = {
    id: randomUUID(), name, phone, service, window,
    source: source || 'web', status: 'pending',
    createdAt: new Date().toISOString(),
  };
  if (process.env.DATABASE_URL) {
    await ensureTable();
    await neon(
      `INSERT INTO bookings (id,name,phone,service,window_label,source,status)
       VALUES ($1,$2,$3,$4,$5,$6,'pending')`,
      [booking.id, name, phone, service, window, booking.source]);
  } else {
    memory.set(booking.id, booking);
  }
  return booking;
}

export async function listBookings() {
  let all;
  if (process.env.DATABASE_URL) {
    await ensureTable();
    all = (await neon('SELECT * FROM bookings ORDER BY created_at DESC LIMIT 100'))
      .map(rowToBooking);
  } else {
    all = [...memory.values()].sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  }
  // Pending first, newest first within each group.
  return all.sort((a, b) =>
    (a.status === 'pending' ? 0 : 1) - (b.status === 'pending' ? 0 : 1));
}

export async function setBookingStatus(id, status) {
  if (process.env.DATABASE_URL) {
    await ensureTable();
    const rows = await neon(
      'UPDATE bookings SET status=$2 WHERE id=$1 RETURNING *', [id, status]);
    return rows.length ? rowToBooking(rows[0]) : null;
  }
  const booking = memory.get(id);
  if (!booking) return null;
  booking.status = status;
  return booking;
}

/// Send an SMS via Twilio if configured; otherwise log and no-op (demo mode).
export async function sendSMS(to, body) {
  const { TWILIO_ACCOUNT_SID: sid, TWILIO_AUTH_TOKEN: token, TWILIO_FROM: from } = process.env;
  if (!sid || !token || !from) {
    console.log(`[demo SMS -> ${to}] ${body}`);
    return { sent: false, demo: true };
  }
  const res = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`, {
      method: 'POST',
      headers: {
        Authorization: 'Basic ' + Buffer.from(`${sid}:${token}`).toString('base64'),
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: new URLSearchParams({ To: to, From: from, Body: body }),
    });
  if (!res.ok) throw new Error(`Twilio ${res.status}: ${await res.text()}`);
  return { sent: true };
}

export const bookingURL = () =>
  process.env.BOOKING_URL || 'https://theapp-diwas.vercel.app/';

export function json(res, status, body) {
  res.status(status).setHeader('Content-Type', 'application/json');
  res.end(JSON.stringify(body));
}

export function twiml(res, xml) {
  res.status(200).setHeader('Content-Type', 'text/xml');
  res.end(`<?xml version="1.0" encoding="UTF-8"?><Response>${xml}</Response>`);
}

export const escapeXML = (s) => String(s)
  .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  .replace(/"/g, '&quot;').replace(/'/g, '&apos;');

/// Parse a request body that may arrive parsed (JSON), as a raw string
/// (JSON or Twilio's form-encoding), or not at all.
export async function readBody(req) {
  if (req.body && typeof req.body === 'object') return req.body;
  let raw = typeof req.body === 'string' ? req.body : '';
  if (!raw) {
    for await (const chunk of req) raw += chunk;
  }
  if (!raw) return {};
  const type = req.headers['content-type'] || '';
  if (type.includes('application/x-www-form-urlencoded')) {
    return Object.fromEntries(new URLSearchParams(raw));
  }
  try { return JSON.parse(raw); } catch { return {}; }
}
