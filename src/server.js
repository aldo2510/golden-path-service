'use strict';

const http = require('node:http');

const port = process.env.PORT ?? '3000';
let ready = true;

const server = http.createServer((request, response) => {
  const path = request.url.split('?', 1)[0];
  response.setHeader('Content-Type', 'application/json');

  if (request.method === 'GET' && path === '/health/live') {
    response.writeHead(200).end(JSON.stringify({ status: 'ok' }));
  } else if (request.method === 'GET' && path === '/health/ready') {
    response.writeHead(ready ? 200 : 503).end(JSON.stringify({ status: ready ? 'ok' : 'unavailable' }));
  } else if (request.method === 'GET' && path === '/') {
    response.writeHead(200).end(JSON.stringify({ service: 'golden-path-service' }));
  } else {
    response.writeHead(404).end(JSON.stringify({ error: 'not found' }));
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log(`Listening on port ${server.address().port}`);
});

function shutdown() {
  ready = false;
  server.close((error) => {
    if (error) {
      console.error(error);
      process.exitCode = 1;
    }
  });
}

process.once('SIGTERM', shutdown);
process.once('SIGINT', shutdown);
