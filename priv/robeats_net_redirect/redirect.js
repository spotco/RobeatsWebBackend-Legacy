var http = require('http');

http.createServer(function (req, res) {
    res.writeHead(301, { "Location": "https://www.roblox.com/games/698448212/UPDATE-Club-RoBeats-MMO-Rhythm-Game" });
    res.end();
}).listen(80);