// Reste connecté tant que le centre de contrôle est ouvert : le fond d'écran se fige pendant ce temps
// (voir ambiance-audio). Isolé dans son propre fichier : si QtWebSockets manque, seul ce fichier échoue.
import QtQuick
import QtWebSockets

Item { WebSocket { url: "ws://127.0.0.1:47800/centre"; active: true } }
