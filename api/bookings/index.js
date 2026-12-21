import { createBooking, listBookings, json, readBody } from '../_lib.js';

export default async function handler(req, res) {
  try {
    if (req.method === 'GET') {
      return json(res, 200, { bookings: await listBookings() });
    }
    if (req.method === 'POST') {
      const { name, phone, service, window, source } = await readBody(req);
      if (!name || !phone || !service || !window) {
        return json(res, 400, { error: 'name, phone, service and window are required' });
      }
      const booking = await createBooking({
        name: String(name).slice(0, 100), phone: String(phone).slice(0, 30),
        service: String(service).slice(0, 200), window: String(window).slice(0, 100),
        source: source ? String(source).slice(0, 50) : 'web',
      });
      return json(res, 201, { booking });
    }
    return json(res, 405, { error: 'GET or POST only' });
  } catch (err) {
    console.error(err);
    return json(res, 500, { error: 'booking failed' });
  }
}
