import { createBooking, twiml, escapeXML, readBody } from '../_lib.js';

// Inbound SMS webhook: any reply becomes a pending booking for the owner.
// (A customer replying to the missed-call text-back lands here.)
export default async function handler(req, res) {
  const params = { ...req.query, ...(await readBody(req)) };
  const from = params.From || 'unknown';
  const body = (params.Body || '').trim();
  if (body) {
    try {
      await createBooking({
        name: 'Text reply', phone: from,
        service: body.slice(0, 200), window: 'To confirm', source: 'sms-reply',
      });
    } catch (err) { console.error('sms booking failed', err); }
  }
  return twiml(res,
    `<Message>${escapeXML('Giant HVAC: got it — we are confirming your time and will text you right back. $0 due today.')}</Message>`);
}
