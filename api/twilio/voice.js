import { sendSMS, bookingURL, twiml, escapeXML, readBody } from '../_lib.js';

// Voice webhook for the business number.
// - FORWARD_TO set: ring the owner first (20s); only if unanswered/busy do we
//   text back + take voicemail. Answered calls get no text — it wasn't missed.
// - No FORWARD_TO: every call is "missed" — text back + voicemail (demo mode).
export default async function handler(req, res) {
  const params = { ...req.query, ...(await readBody(req)) };
  const caller = params.From;
  const dialStatus = params.DialCallStatus;

  if (process.env.FORWARD_TO && !dialStatus) {
    return twiml(res,
      `<Dial timeout="20" action="/api/twilio/voice" method="POST">` +
      `${escapeXML(process.env.FORWARD_TO)}</Dial>`);
  }
  if (dialStatus === 'completed') {
    return twiml(res, '<Hangup/>');
  }
  if (caller) {
    try {
      await sendSMS(caller,
        `Giant HVAC: sorry we missed your call. Book a free check in 3 taps — ` +
        `$0 due today: ${bookingURL()} Or just reply to this text with what you need.`);
    } catch (err) { console.error('text-back failed', err); }
  }
  return twiml(res,
    `<Say>Thanks for calling Giant H V A C. We can't pick up right now, ` +
    `but we just texted you a booking link. Or leave a message after the tone.</Say>` +
    `<Record maxLength="120" playBeep="true"/>`);
}
