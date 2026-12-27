// server.js port : introduces browsers to each other like PeerJS's public server, for tests on one computer
require(process.env.PEER || 'peer').PeerServer({ port: +process.argv[2], host: '127.0.0.1', path: '/', key: 'peerjs', allow_discovery: false });
