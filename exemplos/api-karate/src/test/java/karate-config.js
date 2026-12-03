function fn() {
  var env = karate.env || 'dev';
  var config = { baseUrl: 'https://reqres.in/api' };
  if (env === 'hml') config.baseUrl = 'https://hml.example.com/api';
  karate.configure('connectTimeout', 5000);
  karate.configure('readTimeout', 10000);
  return config;
}
