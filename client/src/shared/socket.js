import { io } from 'socket.io-client';
import { base_url, socket_path } from './config';

export const socket = io(base_url || undefined, {
  withCredentials: true,
  // WebSocket-only keeps the connection simple through proxies and avoids
  // sticky long-polling sessions.
  transports: ['websocket'],
  path: socket_path,
});
