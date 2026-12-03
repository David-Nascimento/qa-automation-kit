import http from 'k6/http';
import { check } from 'k6';

const BASE_URL = __ENV.BASE_URL || 'https://test-api.k6.io';
export const options = { vus: 1, duration: '10s', thresholds: { http_req_failed: ['rate<0.01'] } };

export default function () {
  const res = http.get(`${BASE_URL}/public/crocodiles/`);
  check(res, { 'status 200': (r) => r.status === 200 });
}
