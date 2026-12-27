'use strict';

// The download is always the newest release on GitHub. Its file must be
// called vesperium.apk.
const fileName = 'vesperium.apk';

function repository() {
  const given = document.querySelector('meta[name="github-repository"]').content.trim();
  if (given) return given;
  const owner = /^([^.]+)\.github\.io$/.exec(location.hostname);
  if (!owner) return null;
  const folder = location.pathname.split('/')[1];
  return `${owner[1]}/${folder && !folder.includes('.') ? folder : location.hostname}`;
}

const buttons = document.querySelectorAll('[data-download]');
const say = (text) => document.querySelectorAll('[data-status]').forEach((it) => { it.textContent = text; });

function close(text) {
  buttons.forEach((it) => {
    it.removeAttribute('href');
    it.setAttribute('aria-disabled', 'true');
    it.textContent = 'Not released yet';
  });
  say(text);
}

const repo = repository();
if (!repo) {
  close('The download works once this page is on GitHub Pages.');
} else {
  buttons.forEach((it) => {
    it.href = `https://github.com/${repo}/releases/latest/download/${fileName}`;
    it.addEventListener('click', () => {
      if (it.hasAttribute('href')) say('Your download has started. Open the file on your Android phone to install the game.');
    });
  });
  for (const [mark, address] of [['source', ''], ['releases', '/releases']]) {
    const link = document.querySelector(`[data-${mark}]`);
    link.href = `https://github.com/${repo}${address}`;
    link.hidden = false;
  }
  // Version and size, if GitHub answers. The button works without them.
  fetch(`https://api.github.com/repos/${repo}/releases/latest`)
    .then(async (answer) => {
      if (answer.status === 404) return close('Come back soon.');
      if (!answer.ok) return;
      const release = await answer.json();
      const file = release.assets.find((it) => it.name === fileName);
      if (!file) return close('Come back soon.');
      const size = Math.round(file.size / 1048576);
      say(`Version ${release.tag_name.replace(/^v/, '')}, ${size} MB. For Android 7.0 or later`);
    })
    .catch(() => {});
}

// The register already knows whoever signs it.
const name = document.getElementById('name');
name.addEventListener('input', () => {
  const typed = name.value.trim();
  document.getElementById('signed').textContent = typed || 'Rowan Vale';
  document.getElementById('found').textContent = typed
    ? 'You have not written anything yet. It was already there, and the ink is seventeen years old.'
    : 'It is already there. The ink is seventeen years old.';
});
