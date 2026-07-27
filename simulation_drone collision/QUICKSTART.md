# Space Situational Awareness System - QUICK START (5 Minutes)

## Prerequisites

- ✅ MATLAB (R2021a or later)
- ✅ Aerospace Toolbox (built into MATLAB Online)
- ✅ Free Space-Track.org account
- ✅ Internet connection

## 5-Minute Setup

### Step 1: Create Space-Track Account (2 minutes)

1. Go to: https://www.space-track.org/
2. Click **"Register"** → Fill in email + password
3. Verify email (check spam folder)
4. ✅ Done! Note your **email address** and **password**

### Step 2: Create Credentials File (1 minute)

Create a text file named **`credentials.txt`** in your MATLAB working directory:

```
john.smith@university.edu
YourPassword123
```

**First line:** Space-Track email  
**Second line:** Space-Track password  

**Location:** Same folder as `main.m`

```
SSA_Project/
  ├── main.m
  ├── config.m
  ├── getTLE.m
  ├── credentials.txt  ← CREATE THIS FILE
  └── ...
```

### Step 3: Run the System (2 minutes)

In MATLAB command window:

```matlab
cd('/path/to/SSA_Project')
main
```

**That's it!** The system will:
1. ✅ Download live satellite data (~2000 active satellites)
2. ✅ Select 50 high-interest satellites (ISS, Hubble, etc.)
3. ✅ Propagate orbits for 24 hours
4. ✅ Detect collision events
5. ✅ Show 3D visualization
6. ✅ Display dashboard with results
7. ✅ Export results to CSV

## What to Expect

### Console Output
```
[INIT] Loading configuration...
[CRED] Credentials validated successfully
[TLE] Downloading latest TLE data...
[TLE] Successfully parsed 2847 satellites
[SAT] Selected 50 satellites of interest
[PROP] Propagating orbits for 24-hour period...
[COLL] Performing collision detection analysis...
[VIZ] Creating 3D visualization...
[EXPORT] Exporting results to CSV files...
[DASH] Displaying system dashboard...
```

### Runtime: 3-5 minutes total

### Outputs
- **3D Visualization:** Interactive satellite orbits (click "Play")
- **Dashboard:** 6-panel analysis view
- **CSV Files:** Detailed data in `SSA_Results/` folder

## Customize Analysis

### Use Different Number of Satellites

Edit `main.m`, after line `config = Config();` add:

```matlab
config.maxSatellites_override = 100;  % Analyze 100 satellites instead of 50
```

### Use Stricter Collision Detection

```matlab
config.collisionThreshold_override = 0.5;  % Alert if closer than 500 meters
```

### Analyze Different Time Period

```matlab
config.analysisStartTime_override = now() + 1;    % Start tomorrow
config.analysisEndTime_override = now() + 3;      % End in 3 days
```

### Faster Analysis (1 minute)

```matlab
config.maxSatellites_override = 20;      % Fewer satellites
config.timeStep_override = 300;           % 5-minute resolution
```

## Troubleshooting

### "Undefined function 'satelliteScenario'"
→ Install Aerospace Toolbox via Add-Ons

### "Invalid username or password"
→ Verify credentials.txt has correct email and password on separate lines

### "Failed to download TLE data"
→ Check internet connection, verify space-track.org is accessible

### "Out of memory" error
→ Reduce `maxSatellites_override` (use 20-30 instead of 100+)

## Key Files

| File | Purpose |
|------|---------|
| `main.m` | Run this to start |
| `config.m` | All settings are here |
| `getTLE.m` | Downloads satellite data |
| `loadSatellites.m` | Sets up 3D scenario |
| `collisionDetection.m` | Finds close satellites |
| `dashboard.m` | Shows results visually |
| `helperFunctions.m` | Utility functions |

## Next Steps

1. ✅ Run `main` to see it work
2. 📊 Explore the dashboard and 3D viewer
3. 📁 Check `SSA_Results/` for exported data
4. ⚙️ Edit `config.m` to customize parameters
5. 📖 Read `README.md` for full documentation

## What Gets Detected?

The system finds:

**Collision Events** (< 1 km apart)
- Most likely in low Earth orbit (LEO)
- ISS and other LEO satellites

**Close Approaches** (1-10 km apart)
- Much more common
- Monitored for trend analysis

**Risk Scores**
- Based on distance and relative velocity
- 0% = no risk, 100% = imminent collision

## Example Results

### Collision Events Detected
```
ISS <-> GPS_SATELLITE at 0.850 km (Risk: 87.5%)
DEBRIS_2024A <-> FALCON_9 at 0.234 km (Risk: 92.1%)
```

### Close Approaches
```
HUBBLE <-> IRIDIUM_46 at 2.340 km (Risk: 45.2%)
ISS <-> ACTIVE_DEBRIS at 5.670 km (Risk: 28.1%)
```

### Statistics
```
Total Satellites: 50
Collision Threshold: 1.0 km
Close Approaches: 12
Critical Collisions: 0
Overall Risk Level: LOW (GREEN)
```

## Questions?

**For Space-Track Issues:**
- Visit: https://www.space-track.org/
- Email: support@space-track.org

**For MATLAB Issues:**
- MathWorks Support: https://www.mathworks.com/support/

**For SSA System:**
- Read the full `README.md` for technical details

---

## One-Liner Quick Start

```matlab
cd('SSA_Project'); main
```

That's all you need! 🚀
