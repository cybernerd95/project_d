# Space Situational Awareness System - FIXED VERSION 2.0

## Quick Start (5 Minutes)

### Prerequisites
- MATLAB R2021a or later
- Aerospace Toolbox
- Python with `requests` library
- Space-Track.org account (free)

### Step 1: Create Space-Track Account
1. Go to https://www.space-track.org/
2. Click **Register** and create account
3. Verify your email

### Step 2: Create Credentials File
Create `credentials.txt` in your MATLAB working directory with:

```
your.email@example.com
YourPassword123
```

**First line:** Space-Track email  
**Second line:** Space-Track password

### Step 3: Run the System
```matlab
cd('/path/to/SSA_Project')
main
```

## What This Fixed Version Does

✅ **Uses Python-based authentication** - Bypasses MATLAB webread authentication issues  
✅ **Python requests library** - Creates persistent session for Space-Track  
✅ **Direct JSON parsing** - Cleaner response handling  
✅ **Automatic TLE download** - ~2000 active satellites  
✅ **Satellite selection** - ISS, Hubble, and other high-interest satellites  
✅ **24-hour orbit propagation** - SGP4 model  
✅ **Collision detection** - Identifies close approaches  
✅ **3D visualization** - Interactive satellite viewer  
✅ **Dashboard** - System status and risk analysis  
✅ **CSV export** - All results exported

## File Structure

```
SSA_Project/
├── main.m                    # Main entry point - RUN THIS
├── Config.m                  # Configuration class
├── getTLE.m                  # Python-based TLE downloader (FIXED)
├── loadSatellites.m          # Load satellites into scenario
├── collisionDetection.m      # Collision analysis
├── dashboard.m               # Visualization dashboard
├── helperFunctions.m         # Utility functions
├── credentials.txt           # CREATE THIS (username/password)
└── SSA_Results/             # Output folder (auto-created)
    ├── satellite_positions.csv
    ├── collision_events.csv
    ├── closest_approaches.csv
    ├── summary_report.txt
    └── SSA_log_*.txt
```

## Key Improvements in v2.0

### Python-Based Authentication
The original code used MATLAB's `webread()` with basic authentication, which doesn't work well with Space-Track.org. 

**Solution:** Uses Python's `requests` library to:
- Create an authenticated session
- Handle cookies properly
- Bypass authentication errors

### Code Fix in getTLE.m
```matlab
% OLD (doesn't work):
options.Username = username;
options.Password = password;
response = webread(url, options);  % FAILS with Space-Track

% NEW (works):
requests = py.importlib.import_module("requests");
session = requests.Session();
resp = session.post(loginURL, pyargs("data", payload));  % SUCCESS
```

## Usage Examples

### Run with Default Settings
```matlab
main
```

### Customize Number of Satellites
Edit the line in `main.m`:
```matlab
config.maxSatellites = 100;  % Analyze 100 satellites instead of 50
```

### Faster Analysis
Edit the line in `main.m`:
```matlab
config.timeStep = 300;  % 5-minute resolution instead of 1-minute
```

### Different Time Period
Edit the lines in `main.m`:
```matlab
config.analysisStartTime = now() + 1;    % Start tomorrow
config.analysisEndTime = now() + 3;      % End in 3 days
```

## Troubleshooting

### "Invalid username or password"
- Verify credentials.txt format
- Test login at https://www.space-track.org/
- No extra spaces or quotes in credentials.txt

### "Python requests module not available"
- Install Python (if not already installed)
- Run: `pip install requests`
- Verify Python is in MATLAB's Python path

### "Undefined function 'satelliteScenario'"
- Install Aerospace Toolbox
- MATLAB Add-Ons → Get Add-Ons → Search "Aerospace Toolbox"

### Out of Memory
- Reduce maxSatellites to 20-30
- Increase timeStep to 300 seconds

### No TLE data returned
- Check internet connection
- Verify Space-Track.org is accessible
- Try manually at: https://www.space-track.org/
- Space-Track might be temporarily down

## Understanding Output

### Console Output
```
[INIT] Loading configuration...
[CRED] Credentials loaded successfully
[TLE] Starting TLE data download from Space-Track.org
[TLE] Python requests module loaded successfully
[TLE] Creating authenticated session...
[TLE] Authenticating with Space-Track.org...
[TLE] Authentication successful
[TLE] Successfully downloaded 2847 satellite records
[PROP] Propagating orbits for 24-hour period...
[COLL] Collision Detection Summary
[VIZ] Satellite Scenario Viewer opened
[DASH] Dashboard displayed successfully
[EXPORT] Results exported to CSV files
```

### Dashboard Panels
1. **System Status** - Overall configuration and statistics
2. **Collision Timeline** - Events over time with risk scores
3. **Risk Distribution** - Histogram of all risk scores
4. **Altitude Distribution** - Satellite altitude ranges
5. **High-Risk Events** - Top 10 events to watch
6. **Orbital Elements** - Inclination vs altitude scatter plot

### CSV Exports
- **satellite_positions.csv** - Position/velocity data for all satellites
- **collision_events.csv** - Collision events with risk scores
- **closest_approaches.csv** - Close approach events
- **summary_report.txt** - Text summary of analysis

## Technical Details

### SGP4 Propagation
The system uses MATLAB's Aerospace Toolbox SGP4 propagation model, which accounts for:
- Atmospheric drag
- Earth oblateness (J2)
- Solar radiation pressure
- Gravitational perturbations

### Risk Scoring
Risk score = weighted combination of:
- **Distance component:** e^(-(d²/2σ²))
- **Velocity component:** 1 - e^(-(v²/σ²))
- **Default weights:** 60% distance, 40% velocity

### Collision Thresholds
- **Collision:** < 1.0 km (configurable)
- **Close Approach:** < 10.0 km (configurable)
- **Risk Score Threshold:** > 0.1 (10%) for alerts

## Performance Notes

- **TLE Download:** 1-2 minutes (depends on internet)
- **Orbit Propagation:** 2-3 minutes for 50 satellites
- **Collision Detection:** 1-2 minutes
- **Total Runtime:** 5-8 minutes

### Optimization Tips
- Use fewer satellites: `config.maxSatellites = 20`
- Use larger time step: `config.timeStep = 300` (5 minutes)
- Shorter analysis period: `config.analysisEndTime = now() + 0.5` (12 hours)

## Questions?

**Space-Track Help:**
- Website: https://www.space-track.org/
- Support: https://www.space-Track.org/documentation

**MATLAB Help:**
- Aerospace Toolbox: https://www.mathworks.com/products/aerospace.html
- Documentation: https://www.mathworks.com/help/aerospace/

## License

Educational use - Space Situational Awareness System
Based on TLE data from Space-Track.org (Public domain)

---

## Version History

**v2.0 (Current)**
- Fixed Space-Track authentication using Python requests
- Cleaner error handling
- Better JSON parsing

**v1.0**
- Original MATLAB webread-based authentication
- Had Space-Track login issues

---

Happy tracking! 🛰️
