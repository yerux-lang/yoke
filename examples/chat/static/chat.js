const scheme = location.protocol === 'https:' ? 'wss://' : 'ws://';
const ws = new WebSocket(scheme + location.host + location.pathname + '/ws');
const log = document.getElementById('log');
ws.onmessage = event => {
  const message = JSON.parse(event.data);
  const item = document.createElement('li');
  item.textContent = message.name + ': ' + message.text;
  log.append(item);
};
document.getElementById('say').onsubmit = event => {
  event.preventDefault();
  const input = document.getElementById('text');
  if (input.value) ws.send(input.value);
  input.value = '';
};
