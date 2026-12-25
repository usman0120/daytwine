import { say } from '/words.js';

// The same letters as lib/domain/invite_code.dart.
const code = decodeURIComponent(location.pathname.split('/').filter(Boolean).pop() ?? '')
  .toUpperCase()
  .replace(/[\s-]/g, '');
const isWhole = /^[A-HJ-NP-Z2-9]{10}$/.test(code);

document.querySelector('#whole').hidden = !isWhole;
document.querySelector('#broken').hidden = isWhole;
if (isWhole) {
  document.title = say('invite.title', document.title);
  document.querySelector('#code').textContent = code.match(/.{1,4}/g).join('-');
  document.querySelector('#open').href =
    `intent://${location.host}/i/${code}#Intent;scheme=https;package=com.daytwine.app;end`;
}
