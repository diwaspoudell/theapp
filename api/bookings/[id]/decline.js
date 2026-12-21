import { setBookingStatus, sendSMS, json } from '../../_lib.js';

export default async function handler(req, res) {
  if (req.method !== 'POST') return json(res, 405, { error: 'POST only' });
  try {
    const booking = await setBookingStatus(req.query.id, 'declined');
    if (!booking) return json(res, 404, { error: 'booking not found' });
    const text = 'decline' === 'approve'
      ? `Giant HVAC: you're confirmed — ${booking.service}, ${booking.window}. $0 due today; we diagnose first and quote before any work. Reply here if anything changes.`
      : `Giant HVAC: sorry, we can't take ${booking.service} (${booking.window}). Reply with another time and we'll fit you in.`;
    let sms = { sent: false };
    try { sms = await sendSMS(booking.phone, text); }
    catch (err) { console.error('SMS failed', err); }
    return json(res, 200, { booking, smsSent: sms.sent });
  } catch (err) {
    console.error(err);
    return json(res, 500, { error: 'update failed' });
  }
}
