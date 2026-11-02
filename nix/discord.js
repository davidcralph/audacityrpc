const { Client } = require('@xhayper/discord-rpc');

const CLIENT_ID = '1566613316766535700';
let rpc = null;

// new client each time, as a failed one hands back its old rejection for a while
const connect = async () => {
  if (rpc && rpc.isConnected) return;

  // the library leaves these running if Discord goes away first
  if (rpc) {
    clearInterval(rpc.transport.heartbeatTimer);
    clearTimeout(rpc.transport.timeoutTimer);
    rpc = null;
  }

  const client = new Client({ clientId: CLIENT_ID });
  try {
    await client.login();
  } catch (e) {
    await client.destroy();
    throw e;
  }

  // the library stops listening for socket errors once connected
  client.transport.socket.on('error', (e) => console.log(`Lost Discord: ${e.message}`));
  rpc = client;
};

const setActivity = (activity) => {
  rpc.user.setActivity(activity);
};

const clearActivity = () => {
  rpc.user.clearActivity();
};

module.exports = { connect, setActivity, clearActivity };
