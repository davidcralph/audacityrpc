const { execFileSync } = require('child_process');
const find = require('find-process');

const fs = require('fs');
const os = require('os');
const path = require('path');

const isMac = process.platform === 'darwin';
const versions = new Map();

const dataDir = () => {
  if (isMac) return path.join(os.homedir(), 'Library/Application Support/audacity');

  const legacy = path.join(os.homedir(), '.audacity-data');
  if (fs.existsSync(legacy)) return legacy;
  return path.join(process.env.XDG_DATA_HOME || path.join(os.homedir(), '.local/share'), 'audacity');
};

const openFiles = (pid) => {
  if (isMac) {
    return execFileSync('lsof', ['-p', String(pid), '-Fn'], { encoding: 'utf8' })
      .split('\n')
      .filter((line) => line.startsWith('n'))
      .map((line) => line.slice(1));
  }

  const fds = `/proc/${pid}/fd`;
  return fs.readdirSync(fds).map((fd) => fs.readlinkSync(path.join(fds, fd)));
};

// keeps saved project open
const projectName = (pid) => {
  if (process.env.AUDACITY_RPC_HIDE_TITLE) return '';

  try {
    const name = path.basename(openFiles(pid).find((file) => file.endsWith('.aup3')) || '', '.aup3');
    return name.startsWith('New Project') ? '' : name; // unsaved projects use this temp name
  } catch (e) {
    return '';
  }
};

const readVersion = (exe) => {
  try {
    if (isMac) {
      const plist = path.join(exe, '../../Info.plist');
      return execFileSync('plutil', ['-extract', 'CFBundleShortVersionString', 'raw', plist], { encoding: 'utf8' }).trim();
    }

    return execFileSync(exe, ['--version'], { encoding: 'utf8', timeout: 5000 }).match(/Audacity v(\S+)/)[1];
  } catch (e) {
    return '';
  }
};

const countPlugins = () => {
  const pluginsPath = path.join(dataDir(), 'Plug-Ins');

  // if the user hasn't deleted the folder
  if (fs.existsSync(pluginsPath)) {
    try {
      return fs.readdirSync(pluginsPath).length;
    } catch (e) {
      console.log('Failed to get plugins count');
    }
  }
  return 0;
};

// null if Audacity isn't open
const getInfo = async () => {
  const list = await find('name', isMac ? 'Audacity' : 'audacity', true);
  if (list.length === 0) return null;

  const { pid, bin } = list[0];

  if (!versions.has(pid)) {
    versions.set(pid, readVersion(isMac ? bin : fs.readlinkSync(`/proc/${pid}/exe`)));
  }

  return { 
    project: projectName(pid), 
    plugins: countPlugins(), 
    version: versions.get(pid) 
  };
};

module.exports = { getInfo };
