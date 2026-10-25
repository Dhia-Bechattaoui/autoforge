#!/usr/bin/env node
/**
 * 🏎️ AutoForge Production Mock Car Server
 *
 * Emulates a real connected vehicle ECU, CAN-bus network, and ELM327 OBD-II adapter.
 *
 * Features:
 *  1. ELM327 OBD-II Socket Server (Port 35000):
 *     - Standard AT commands (ATZ, ATE0, ATSP0, ATRV, etc.)
 *     - SAE J1979 Mode 01 Live PIDs (RPM, Speed, Coolant, Throttle, Load, Battery)
 *     - SAE J1979 Mode 03 / Mode 04 DTC Fault Code Reading & Clearing
 *  2. HTTP REST & Server-Sent Events (SSE) Bus (Port 35001):
 *     - GET  /api/car/state        -> Complete vehicle state JSON
 *     - POST /api/car/control      -> Direct telemetry and actuator control
 *     - GET  /api/car/stream       -> 20 Hz real-time CAN-bus event stream
 *     - POST /api/car/dtc/inject   -> Injects ECU fault codes
 *     - POST /api/car/dtc/clear    -> Clears active DTCs
 *  3. Interactive Terminal HUD & Keyboard Controls:
 *     - [W] Accel | [S] Brake | [P/R/N/D] Shift Transmission
 *     - [1/2/3/4] Doors (FL/FR/RL/RR) | [F] Frunk | [T] Trunk | [L] Lock
 *     - [E] Inject Check Engine DTC | [C] Clear DTCs | [A] Autonomous Cruise
 */

const net = require('net');
const http = require('http');
const readline = require('readline');

// ==========================================
// 1. Vehicle Telemetry & Powertrain State
// ==========================================
const carState = {
  // Powertrain
  speed: 0,          // km/h
  rpm: 0,            // RPM
  gear: 'P',         // 'P', 'R', 'N', 'D'
  driveMode: 'Comfort', // 'Comfort', 'Sport', 'Eco'
  powerKw: 0.0,      // kW (+ motor output, - regen)
  batteryLevel: 82,  // %
  batteryVoltage: 13.8, // 12V bus voltage
  coolantTemp: 88.5, // °C
  cabinTemp: 21.5,   // °C
  throttlePercent: 0,// %
  engineLoad: 12,    // %
  odometerKm: 12450.6,
  tripKm: 34.2,

  // Body Actuators
  doors: {
    FL: false,
    FR: false,
    RL: false,
    RR: false,
    frunk: false,
    trunk: false,
    chargePort: false
  },
  isLocked: false,
  sentryActive: true,

  // Lighting & Climate
  lights: {
    mode: 'AUTO',
    highBeams: false,
    fogLights: false,
    hazards: false,
    ambientColor: 0 // Cyan
  },
  climate: {
    driverTemp: 21.5,
    passengerTemp: 22.0,
    fanSpeed: 3,
    ac: true,
    frontDefrost: false,
    rearDefrost: false,
    seatWarmers: [1, 0]
  },

  // TPMS (Tire Pressures in PSI)
  tpms: {
    FL: 35,
    FR: 35,
    RL: 34,
    RR: 34
  },

  // Active DTC Fault Codes (SAE J2012)
  dtcCodes: ['P0300', 'P0171', 'C0035'],

  // Simulation flags
  autoCruise: false,
  connectedClients: 0
};

// Physics tick interval (30 Hz)
setInterval(() => {
  tickPhysics();
  broadcastSse();
}, 33);

function tickPhysics() {
  if (carState.autoCruise) {
    if (carState.gear !== 'D') carState.gear = 'D';
    if (carState.speed < 118) {
      carState.speed += 0.8;
      carState.powerKw = 42.5;
    } else if (carState.speed > 122) {
      carState.speed -= 0.6;
      carState.powerKw = -18.0;
    }
  }

  // Calculate RPM from Speed and Gear
  if (carState.gear === 'P' || carState.gear === 'N') {
    carState.rpm = carState.rpm > 850 ? Math.max(850, carState.rpm - 80) : 850;
    if (carState.speed > 0) carState.speed = Math.max(0, carState.speed - 2.5);
  } else if (carState.gear === 'D' || carState.gear === 'R') {
    carState.rpm = Math.round(850 + (carState.speed * 28.5));
  }

  // Throttle & Engine Load derived from power & speed
  carState.throttlePercent = Math.min(100, Math.max(0, Math.round((carState.speed / 240) * 100)));
  carState.engineLoad = Math.min(99, Math.max(8, Math.round(15 + (carState.speed * 0.35))));

  // High Voltage Battery Drain / Regen
  if (carState.speed > 0) {
    carState.tripKm = parseFloat((carState.tripKm + 0.0008).toFixed(3));
    carState.odometerKm = parseFloat((carState.odometerKm + 0.0008).toFixed(3));
    if (Math.random() < 0.01 && carState.batteryLevel > 1) {
      carState.batteryLevel -= 1;
    }
  }
}

// ==========================================
// 2. ELM327 OBD-II Raw TCP Server (:35000)
// ==========================================
const OBD_PORT = 35000;
const obdServer = net.createServer((socket) => {
  carState.connectedClients++;
  renderHud();

  let inputBuffer = '';

  socket.on('data', (chunk) => {
    inputBuffer += chunk.toString('ascii');
    while (inputBuffer.includes('\r') || inputBuffer.includes('\n')) {
      const idx = inputBuffer.search(/[\r\n]/);
      const command = inputBuffer.substring(0, idx).trim();
      inputBuffer = inputBuffer.substring(idx + 1);

      if (command.length > 0) {
        handleObdCommand(socket, command);
      }
    }
  });

  socket.on('close', () => {
    carState.connectedClients = Math.max(0, carState.connectedClients - 1);
    renderHud();
  });

  socket.on('error', () => {
    carState.connectedClients = Math.max(0, carState.connectedClients - 1);
  });
});

function handleObdCommand(socket, rawCmd) {
  const cmd = rawCmd.toUpperCase().replace(/\s+/g, '');

  let response = '';

  // ELM327 AT Commands
  if (cmd.startsWith('AT')) {
    if (cmd === 'ATZ') {
      response = '\r\rELM327 v1.5';
    } else if (cmd === 'ATE0' || cmd === 'ATE1' || cmd === 'ATSP0' || cmd === 'ATH0' || cmd === 'ATL0') {
      response = 'OK';
    } else if (cmd === 'ATRV') {
      response = `${carState.batteryVoltage.toFixed(1)}V`;
    } else if (cmd === 'ATDP') {
      response = 'ISO 15765-4 (CAN 11/500)';
    } else {
      response = 'OK';
    }
  }
  // Mode 01: Real-Time Powertrain PIDs
  else if (cmd.startsWith('01')) {
    const pid = cmd.substring(2);

    switch (pid) {
      case '0C': // Engine RPM -> ((A*256)+B)/4
        const rawRpm = Math.round(carState.rpm * 4);
        const aRpm = (rawRpm >> 8) & 0xFF;
        const bRpm = rawRpm & 0xFF;
        response = `41 0C ${toHex(aRpm)} ${toHex(bRpm)}`;
        break;

      case '0D': // Vehicle Speed -> km/h
        response = `41 0D ${toHex(Math.round(carState.speed))}`;
        break;

      case '05': // Coolant Temp -> A - 40
        const rawCoolant = Math.round(carState.coolantTemp + 40);
        response = `41 05 ${toHex(rawCoolant)}`;
        break;

      case '11': // Throttle Position % -> (A*100)/255
        const rawThrottle = Math.round((carState.throttlePercent / 100) * 255);
        response = `41 11 ${toHex(rawThrottle)}`;
        break;

      case '04': // Calculated Engine Load % -> (A*100)/255
        const rawLoad = Math.round((carState.engineLoad / 100) * 255);
        response = `41 04 ${toHex(rawLoad)}`;
        break;

      case '2F': // Fuel / High Voltage Battery SoC %
        const rawBat = Math.round((carState.batteryLevel / 100) * 255);
        response = `41 2F ${toHex(rawBat)}`;
        break;

      case '00': // PIDs Supported [01-20]
        response = '41 00 BE 3F A8 13';
        break;

      default:
        response = 'NO DATA';
        break;
    }
  }
  // Mode 03: Request Diagnostic Trouble Codes (DTCs)
  else if (cmd === '03') {
    if (carState.dtcCodes.length === 0) {
      response = '43 00';
    } else {
      let hexPayload = '43';
      for (const dtc of carState.dtcCodes.slice(0, 3)) {
        hexPayload += ` ${encodeDtc(dtc)}`;
      }
      response = hexPayload;
    }
  }
  // Mode 04: Clear Diagnostic Trouble Codes / Reset MIL
  else if (cmd === '04') {
    carState.dtcCodes = [];
    response = '44';
    renderHud();
  } else {
    response = 'OK';
  }

  // Send ELM327 formatted response ending with carriage return and prompt character '>'
  socket.write(`${response}\r\r>`);
}

function encodeDtc(dtc) {
  const clean = dtc.trim().toUpperCase();
  const prefix = clean.charAt(0);
  let catBits = 0;
  if (prefix === 'P') catBits = 0;
  else if (prefix === 'C') catBits = 1;
  else if (prefix === 'B') catBits = 2;
  else if (prefix === 'U') catBits = 3;

  const d1 = parseInt(clean.charAt(1), 10) || 0;
  const d2 = parseInt(clean.charAt(2), 16) || 0;
  const d3 = parseInt(clean.charAt(3), 16) || 0;
  const d4 = parseInt(clean.charAt(4), 16) || 0;

  const b1 = (catBits << 6) | ((d1 & 0x03) << 4) | (d2 & 0x0F);
  const b2 = ((d3 & 0x0F) << 4) | (d4 & 0x0F);
  return `${toHex(b1)} ${toHex(b2)}`;
}

function toHex(val) {
  return Math.min(255, Math.max(0, val)).toString(16).toUpperCase().padStart(2, '0');
}

obdServer.listen(OBD_PORT, '0.0.0.0', () => {
  renderHud();
});

// ==========================================
// 3. HTTP REST & Server-Sent Events (:35001)
// ==========================================
const HTTP_PORT = 35001;
const sseClients = [];

const httpServer = http.createServer((req, res) => {
  // CORS Headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  const url = req.url.split('?')[0];

  // 1. Full Vehicle State JSON
  if (url === '/api/car/state' && req.method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(carState, null, 2));
    return;
  }

  // 2. Real-time 20 Hz SSE Stream
  if (url === '/api/car/stream' && req.method === 'GET') {
    res.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive'
    });
    res.write(`data: ${JSON.stringify(carState)}\n\n`);
    sseClients.push(res);
    req.on('close', () => {
      const idx = sseClients.indexOf(res);
      if (idx !== -1) sseClients.splice(idx, 1);
    });
    return;
  }

  // 3. Actuator & Control Endpoint
  if (url === '/api/car/control' && req.method === 'POST') {
    let body = '';
    req.on('data', (c) => body += c);
    req.on('end', () => {
      try {
        const payload = JSON.parse(body);
        Object.assign(carState, payload);
        renderHud();
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ status: 'ok', carState }));
      } catch (err) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: err.message }));
      }
    });
    return;
  }

  // 4. Inject DTC Fault
  if (url === '/api/car/dtc/inject' && req.method === 'POST') {
    let body = '';
    req.on('data', (c) => body += c);
    req.on('end', () => {
      try {
        const payload = JSON.parse(body);
        const code = payload.code || 'P0420';
        if (!carState.dtcCodes.includes(code)) {
          carState.dtcCodes.push(code);
        }
        renderHud();
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ status: 'injected', dtcs: carState.dtcCodes }));
      } catch (e) {
        res.writeHead(400);
        res.end();
      }
    });
    return;
  }

  // 5. Clear DTCs
  if (url === '/api/car/dtc/clear' && req.method === 'POST') {
    carState.dtcCodes = [];
    renderHud();
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'cleared', dtcs: [] }));
    return;
  }

  // Root Info Page
  res.writeHead(200, { 'Content-Type': 'text/html' });
  res.end(`
    <html>
      <head><title>AutoForge Mock Car Server</title></head>
      <body style="font-family: monospace; background: #07090E; color: #00E5FF; padding: 24px;">
        <h1>🏎️ AutoForge Production Vehicle Mock Server</h1>
        <p>• ELM327 OBD-II TCP Socket: <b>localhost:${OBD_PORT}</b></p>
        <p>• CAN-bus REST & SSE API: <b>http://localhost:${HTTP_PORT}/api/car/state</b></p>
        <p>• Real-time Stream: <b>http://localhost:${HTTP_PORT}/api/car/stream</b></p>
        <pre>${JSON.stringify(carState, null, 2)}</pre>
      </body>
    </html>
  `);
});

function broadcastSse() {
  if (sseClients.length === 0) return;
  const payload = `data: ${JSON.stringify(carState)}\n\n`;
  for (const client of sseClients) {
    client.write(payload);
  }
}

httpServer.listen(HTTP_PORT, '0.0.0.0', () => {
  if (!process.stdout.isTTY) {
    console.log(`🏎️  AutoForge Mock Car Server active:`);
    console.log(`   • ELM327 OBD-II Socket: 0.0.0.0:${OBD_PORT}`);
    console.log(`   • REST & CAN Stream:    http://0.0.0.0:${HTTP_PORT}/api/car/state`);
    console.log(`   • Real-time SSE Stream: http://0.0.0.0:${HTTP_PORT}/api/car/stream`);
  }
});

// ==========================================
// 4. Interactive Terminal Keyboard HUD
// ==========================================
if (process.stdin.isTTY) {
  readline.emitKeypressEvents(process.stdin);
  process.stdin.setRawMode(true);
}

process.stdin.on('keypress', (str, key) => {
  if (key.ctrl && key.name === 'c' || key.name === 'q') {
    console.clear();
    console.log('\n🏎️  AutoForge Mock Car Server stopped. Goodbye!\n');
    process.exit();
  }

  switch (key.name) {
    case 'w': // Accelerate
      if (carState.gear === 'P' || carState.gear === 'N') carState.gear = 'D';
      carState.speed = Math.min(240, carState.speed + 8);
      carState.powerKw = Math.round(carState.speed * 1.4);
      break;
    case 's': // Brake
      carState.speed = Math.max(0, carState.speed - 12);
      carState.powerKw = -35.0;
      if (carState.speed === 0) carState.powerKw = 0;
      break;
    case 'p':
      carState.gear = 'P';
      carState.speed = 0;
      carState.powerKw = 0;
      carState.autoCruise = false;
      break;
    case 'r':
      carState.gear = 'R';
      break;
    case 'n':
      carState.gear = 'N';
      break;
    case 'd':
      carState.gear = 'D';
      break;
    case '1':
      carState.doors.FL = !carState.doors.FL;
      break;
    case '2':
      carState.doors.FR = !carState.doors.FR;
      break;
    case '3':
      carState.doors.RL = !carState.doors.RL;
      break;
    case '4':
      carState.doors.RR = !carState.doors.RR;
      break;
    case 'f':
      carState.doors.frunk = !carState.doors.frunk;
      break;
    case 't':
      carState.doors.trunk = !carState.doors.trunk;
      break;
    case 'c':
      carState.doors.chargePort = !carState.doors.chargePort;
      break;
    case 'l':
      carState.isLocked = !carState.isLocked;
      break;
    case 'e': // Inject DTC
      if (!carState.dtcCodes.includes('P0420')) {
        carState.dtcCodes.push('P0420');
      } else if (!carState.dtcCodes.includes('U0100')) {
        carState.dtcCodes.push('U0100');
      }
      break;
    case 'k': // Clear DTCs
      carState.dtcCodes = [];
      break;
    case 'a': // Autonomous Cruise
      carState.autoCruise = !carState.autoCruise;
      break;
  }
  renderHud();
});

function renderHud() {
  if (!process.stdout.isTTY) return;
  console.clear();
  const c = carState;

  const fl = c.doors.FL ? 'OPEN ' : 'SHUT ';
  const fr = c.doors.FR ? 'OPEN ' : 'SHUT ';
  const rl = c.doors.RL ? 'OPEN ' : 'SHUT ';
  const rr = c.doors.RR ? 'OPEN ' : 'SHUT ';
  const fk = c.doors.frunk ? 'OPEN ' : 'SHUT ';
  const tk = c.doors.trunk ? 'OPEN ' : 'SHUT ';
  const lock = c.isLocked ? 'LOCKED 🔒' : 'UNLOCKED 🔓';

  console.log(`
\x1b[1m\x1b[36m╔═══════════════════════════════════════════════════════════════════════════════╗
║                      🏎️   AUTOMETRIC MOCK CAR SERVER (NODE.JS)                 ║
║   ELM327 OBD-II: \x1b[32m0.0.0.0:${OBD_PORT}\x1b[36m  │  REST & CAN Stream: \x1b[32mhttp://localhost:${HTTP_PORT}\x1b[36m      ║
╚═══════════════════════════════════════════════════════════════════════════════╝\x1b[0m

  \x1b[1m\x1b[37m[ POWERTRAIN TELEMETRY ]\x1b[0m
  Speed:   \x1b[1m\x1b[33m${c.speed.toString().padStart(3, ' ')} km/h\x1b[0m   RPM:     \x1b[1m\x1b[32m${c.rpm.toString().padStart(4, ' ')}\x1b[0m       Gear:   \x1b[1m\x1b[35m[ ${c.gear} ]\x1b[0m
  Power:   \x1b[36m${(c.powerKw > 0 ? '+' : '') + c.powerKw.toFixed(1)} kW\x1b[0m      Battery: \x1b[32m${c.batteryLevel}%\x1b[0m (${c.batteryVoltage.toFixed(1)}V)  Coolant: \x1b[33m${c.coolantTemp.toFixed(1)}°C\x1b[0m
  Cruise:  ${c.autoCruise ? '\x1b[32mON (Auto-Drive)\x1b[0m' : '\x1b[90mOFF\x1b[0m'}           Clients: \x1b[36m${c.connectedClients} active socket\x1b[0m

  \x1b[1m\x1b[37m[ BODY & ACTUATORS ]\x1b[0m
  Doors:   Front: [FL: ${fl}] [FR: ${fr}]  Rear: [RL: ${rl}] [RR: ${rr}]
  Lids:    Frunk: [${fk}]  Trunk: [${tk}]  Charge Port: [${c.doors.chargePort ? 'OPEN' : 'SHUT'}]
  Lock:    ${lock}

  \x1b[1m\x1b[37m[ DIAGNOSTICS & DTCs ]\x1b[0m
  Faults:  ${c.dtcCodes.length > 0 ? `\x1b[31m${c.dtcCodes.length} DTC Codes: [ ${c.dtcCodes.join(', ')} ]\x1b[0m` : '\x1b[32m0 Faults (ECU Clean)\x1b[0m'}

\x1b[90m─────────────────────────────────────────────────────────────────────────────────\x1b[0m
  \x1b[1m\x1b[36mKEYBOARD CONTROLS:\x1b[0m
  [\x1b[1mW\x1b[0m] Accel  [\x1b[1mS\x1b[0m] Brake   [\x1b[1mP\x1b[0m][\x1b[1mR\x1b[0m][\x1b[1mN\x1b[0m][\x1b[1mD\x1b[0m] Shift   [\x1b[1mA\x1b[0m] Auto Cruise Loop
  [\x1b[1m1\x1b[0m] FL Door [\x1b[1m2\x1b[0m] FR Door [\x1b[1m3\x1b[0m] RL Door [\x1b[1m4\x1b[0m] RR Door
  [\x1b[1mF\x1b[0m] Frunk   [\x1b[1mT\x1b[0m] Trunk   [\x1b[1mC\x1b[0m] Charge  [\x1b[1mL\x1b[0m] Toggle Lock
  [\x1b[1mE\x1b[0m] Inject Check Engine DTC   [\x1b[1mK\x1b[0m] Clear DTC Faults
  [\x1b[1mQ\x1b[0m] Quit Server
`);
}
