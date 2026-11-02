const audacity = require('./audacity');
const discord = require('./discord');

if (process.platform !== 'darwin' && process.platform !== 'linux') {
  console.log('Only Linux and macOS are supported here, see the win folder for Windows');
  process.exit(1);
}

const MAX_TITLE = 114; // discord limit
const timestamp = new Date().getTime();

const setRPC = async () => {
  try {
    await discord.connect();
  } catch (e) {
    console.log(`Couldn't connect to Discord: ${e.message}`);
    return;
  }

  try {
    const info = await audacity.getInfo();
    if (!info) {
      console.log('Audacity isn\'t open');
      discord.clearActivity();
      return;
    }

    // If the user has nothing saved open, we assume they are working on something. todo: check if focused
    const title = info.project ? `Working on ${info.project.slice(0, MAX_TITLE)}` : 'Working on a project';

    discord.setActivity({
      details: title,
      state: `Plugins: ${info.plugins}`,
      largeImageKey: 'audacity',
      largeImageText: `Audacity ${info.version}`.trim(),
      startTimestamp: timestamp
    });
  } catch (e) {
    console.log(e);
  }
}

setRPC().then(() => {
  setInterval(setRPC, 15000);
});
