'use strict';

const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { test } = require('node:test');
const assert = require('node:assert/strict');

test('serves health checks and rejects unknown routes', async (t) => {
  const child = spawn(process.execPath, ['src/server.js'], {
    env: { ...process.env, PORT: '0' },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  t.after(() => {
    if (child.exitCode === null) child.kill('SIGTERM');
  });

  const [message] = await once(child.stdout, 'data');
  const port = Number(message.toString().match(/port (\d+)/)[1]);
  for (const path of ['/', '/health/live', '/health/ready']) {
    const response = await fetch(`http://127.0.0.1:${port}${path}`);
    assert.equal(response.status, 200);
    assert.equal(response.headers.get('content-type'), 'application/json');
  }
  assert.equal((await fetch(`http://127.0.0.1:${port}/missing`)).status, 404);
  assert.equal((await fetch(`http://127.0.0.1:${port}/health/live?check=1`)).status, 200);
  assert.equal((await fetch(`http://127.0.0.1:${port}/health/live`, { method: 'POST' })).status, 404);
  child.kill('SIGTERM');
  const [code, signal] = await once(child, 'exit');
  assert.equal(code, 0);
  assert.equal(signal, null);
});
