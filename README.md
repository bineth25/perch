# perch 🐟

> A small watcher for a home aquarium.

perch keeps an eye on my freshwater tank. Every few minutes it reads the latest sensor readings (water temperature, pH, ammonia and water level), compares them with the safe ranges I've set, and sends a Telegram message when something drifts out of range. The rest of the time it stays quiet.

## How it works

- **Readings**: the sensor hub posts readings to a small feed; perch reads the newest ones on each run.
- **Ranges**: each reading has a safe range and a warning range. A reading outside the safe range gets a 1–3 ⭐ urgency score.
- **Alerts**: urgent readings go to Telegram. Discord and WhatsApp are optional.
- **Memory**: `seen.json` keeps fingerprints of readings already handled, so the same alert is never sent twice. `health.json` keeps daily counts and flags a sensor that stops reporting.
- **Daily check-in**: every morning it sends a short summary of the day before.

Sensor addresses and ranges live in a repository secret, not in the repo. `config.example.json` shows the format.

## Running it

GitHub Actions runs `perch.py` every 10 minutes, with a quiet period at night. To try it locally:

```bash
pip install -r requirements.txt
python perch.py --dry-run --all   # read every sensor now, print alerts, send nothing
```

The logs only show counts, never the readings themselves.

## Tank notes

- 120 L planted tank, kept at 24–27 °C.
- Water changes every Sunday; ammonia alerts are muted for an hour afterwards.
- If a sensor goes quiet for a few runs, perch sends a ⚠️ and a ✅ when it's back.
