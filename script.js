const download = document.getElementById('release-link');
const repo = document.getElementById('repo-link');
const isPages = location.hostname.endsWith('.github.io');
if (isPages) {
  const owner = location.hostname.slice(0, -'.github.io'.length);
  const project = location.pathname.split('/').filter(Boolean)[0] || `${owner}.github.io`;
  const base = `https://github.com/${encodeURIComponent(owner)}/${encodeURIComponent(project)}`;
  download.href = `${base}/releases/latest`;
  repo.href = base;
} else {
  download.href = '../VoiceBridge-Setup.exe';
  download.textContent = 'Pobierz instalator ↗';
  repo.href = 'https://github.com/';
  repo.textContent = 'GitHub';
}
