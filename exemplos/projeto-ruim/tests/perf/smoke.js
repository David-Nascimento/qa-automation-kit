import http from 'k6/http';

export default function () {
  console.log('rodando');
  http.get('https://api.meu-sistema.com/users');
}
