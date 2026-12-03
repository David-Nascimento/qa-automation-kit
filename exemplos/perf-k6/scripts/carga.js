import http from 'k6/http';
import { check } from 'k6';

export const options = {
  stages: [{ duration: '30s', target: 20 }, { duration: '1m', target: 20 }],
};

export default function () {
  console.log('iniciando iteração');
  const res = http.get('https://test-api.k6.io/public/crocodiles/');
  check(res, { 'status 200': (r) => r.status === 200 });
}
