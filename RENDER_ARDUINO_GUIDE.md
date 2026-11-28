# Connect your Arduino Uno to the GRAMSURAKSHA site on Render

How the data travels (the Uno has no Wi-Fi, so it cannot talk to Render by itself):

    Arduino Uno + sensors --Bluetooth (HC-05)--> your PC (gs_bt_bridge.py) --internet (HTTPS)--> Render site --> Groq AI
                          \--USB cable also works instead of Bluetooth--/

The PC must stay on and running the bridge while you want live data.

## Part 1 - Put the site on Render (once)
1. Make a GitHub repository and upload everything in this folder. `.env.gs` is already blank of keys; `.gitignore` keeps it out anyway. NEVER upload a file that contains your real key.
2. render.com > New + > Web Service > pick the repo. (Or New + > Blueprint: `render.yaml` fills everything in.)
   - Runtime: Python 3 | Build Command: `pip install -r requirements.txt` | Start Command: `python gs_backend/gs_stdlib_server.py`
   - Instance type: Free is fine for the exhibition (see "Free plan" below).
3. Environment tab, add:
   - `GROQ_API_KEY` = your Groq key (gsk_...)
   - `GS_AI_PROVIDER` = `groq`
   - `GS_ADMIN_TOKEN` = a long random string (you need it only for the admin screens)
   - `GS_DEVICE_ID` = `uno-tank-1`
   - `GS_DEVICE_TOKEN` = another long random string, at least 16 characters. Write it down: the bridge needs it.
   - `PYTHON_VERSION` = `3.12.3`
4. Deploy. When it says Live, open `https://YOUR-APP-NAME.onrender.com/api/health`: you should see `{"service": "gramsuraksha", ...}`.
5. Open the main page, scroll to "GRAMSURAKSHA AI" and press "Test connection". It should say it works (groq / openai/gpt-oss-120b).

## Part 2 - The Arduino
1. Wire it as written at the top of `gs_backend/arduino_uno_gramsuraksha/arduino_uno_gramsuraksha.ino` (HC-SR04 D2/D3, DHT11 D4, MQ-7 A2, water level A0, soil A1, HC-05 TXD to D10 and RXD from D11 through the 1k/2k divider). Keep D0/D1 free.
2. Arduino IDE: Tools > Manage Libraries > install "DHT sensor library" (Adafruit, plus "Adafruit Unified Sensor" if asked). Board = Arduino Uno, pick the COM port, Upload.
3. Calibrate: set `DEBUG_RAW` to 1, open Serial Monitor (9600), note the raw soil/water values, set `REF_HEIGHT_CM`, `SOIL_DRY`, `SOIL_WET`, `WATER_TOUCH`, set `DEBUG_RAW` back to 0 and upload again.
4. The Serial Monitor should now print one JSON line every 5 seconds, e.g. `{"distance_cm":24.3,"water_level_cm":5.7,...}`.

## Part 3 - Pair the HC-05 with your PC (Windows)
1. Power the Uno; the HC-05 LED blinks fast. Windows Settings > Bluetooth & devices > Add device > Bluetooth > HC-05. PIN `1234` (or `0000`).
2. Settings > Bluetooth & devices > Devices > More Bluetooth settings > COM Ports tab. Note the port marked **Outgoing** for HC-05, e.g. `COM5`. (Or skip Bluetooth: plug the USB cable and use that COM port, the same JSON goes out over USB.)

## Part 4 - Run the bridge on your PC
1. Install Python 3 (tick "Add to PATH") and run once: `pip install pyserial`
2. Open `START_BRIDGE.bat` in Notepad, set `SITE` (your Render URL), `COMPORT` and `TOKEN` (the `GS_DEVICE_TOKEN` from Render), save, double-click it.
   Or by hand, in the `gs_backend` folder:
   `python gs_bt_bridge.py --port COM5 --device uno-tank-1 --token YOUR_TOKEN --api https://YOUR-APP-NAME.onrender.com`
3. You should see `server awake`, `connected to COM5`, then `posted 1 -> HTTP 201`, `posted 2 -> HTTP 201` ...
4. Open your Render page: the badge switches from "Simulated" to "Live hardware" and the readings follow your sensors. The AI agents now see the live readings.

## Troubleshooting
| You see | Meaning / fix |
|---|---|
| `HTTP 401` | Device id or token does not match `GS_DEVICE_ID` / `GS_DEVICE_TOKEN` on Render. Copy it again. |
| `HTTP 422` | A value is out of range (e.g. wrong `REF_HEIGHT_CM`). Fix the calibration. |
| `server unreachable` for the first minute | Free plan was asleep; Render needs up to ~1 minute to wake. It continues by itself. |
| `serial link lost` | Wrong COM port, HC-05 not paired/out of range, or another program (Serial Monitor) is using the port. Close it. |
| Nothing printed, no JSON | HC-05 TXD/RXD swapped, or baud is not 9600. |
| AI says "provider returned HTTP 401" | The Groq key on Render is wrong; fix it in Environment (Render restarts itself). |
| Page works but no "Live hardware" | Bridge not running, or the page URL differs from the one in `--api`. |

## Free plan notes
- Render's free service sleeps after ~15 minutes without visitors/requests. While the bridge is running it keeps posting, which keeps it awake.
- Free disk is erased on each restart, so stored readings and chat history reset. The device and AI key survive because they come from Environment variables. For permanent history, add a Render Disk (paid) at `/var/data` and set `GS_DB=/var/data/gramsuraksha.db`.
- Groq usage is billed/limited on your Groq account. Rotate the key at console.groq.com if it was ever shared.
