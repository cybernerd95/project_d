# Space Situational Awareness System (SSA) - Complete MATLAB Implementation

## Overview

This is a **production-ready** Space Situational Awareness (SSA) System for a hackathon, built in MATLAB with **live Space-Track.org data integration**, SGP4 orbital propagation, collision detection, and real-time 3D visualization.

**Key Capabilities:**
- ✅ Live TLE data from Space-Track.org (no simulated data)
- ✅ SGP4 orbital propagation via MATLAB Aerospace Toolbox
- ✅ 24-hour orbit prediction
- ✅ Multi-satellite collision detection
- ✅ Risk scoring with configurable thresholds
- ✅ Real-time 3D visualization using `satelliteScenario` and `satelliteScenarioViewer`
- ✅ Animated satellite trajectories
- ✅ Close approach analysis
- ✅ Automated CSV export
- ✅ Comprehensive dashboard
- ✅ Full error handling and logging

---

## System Architecture

### File Structure

```
SSA_Project/
├── main.m                     # Main entry point (run this first)
├── config.m                   # Configuration class (customize here)
├── getTLE.m                   # Space-Track API integration
├── loadSatellites.m           # Satellite scenario setup with SGP4
├── collisionDetection.m       # Collision detection and risk analysis
├── dashboard.m                # Real-time dashboard display
├── helperFunctions.m          # Utility functions
├── credentials.txt            # [CONFIDENTIAL] Space-Track credentials
├── README.md                  # This file
├── INSTALLATION.md            # Detailed installation instructions
└── SSA_Results/               # Auto-generated output directory
    ├── satellite_positions.csv
    ├── collision_events.csv
    ├── closest_approaches.csv
    ├── summary_report.txt
    └── SSA_log_*.txt
```

### Module Responsibilities

| Module | Purpose |
|--------|---------|
| `main.m` | Orchestrates entire workflow: authentication, TLE download, propagation, collision detection, visualization |
| `config.m` | Centralized configuration with 40+ tunable parameters |
| `getTLE.m` | Space-Track API queries with retry logic, exponential backoff, rate limiting |
| `loadSatellites.m` | Creates satellite objects using SGP4 in `satelliteScenario` |
| `collisionDetection.m` | Pairwise satellite distance analysis, risk scoring, event detection |
| `dashboard.m` | Multi-panel visualization: status, timeline, distributions, risk matrix |
| `helperFunctions.m` | Utility functions: orbit prediction, ephemeris calculations, export |

---

## Installation & Setup

### Prerequisites

1. **MATLAB R2021a or later** (R2023b+ recommended)
   - MATLAB Online Student Version compatible ✅
   
2. **Required Toolboxes:**
   - Aerospace Toolbox (for SGP4 propagation)
   - Check installation: `ver` in MATLAB command window

3. **Internet Connection** (for Space-Track.org API access)

4. **Free Space-Track Account** (created below)

### Step 1: Install MATLAB Toolboxes

```matlab
% In MATLAB command window
ver
% Look for "Aerospace Toolbox" in the list
% If missing, use Add-Ons to install it
```

**For MATLAB Online:**
- Aerospace Toolbox is pre-installed in most environments
- Verify by running: `help satelliteScenario`

### Step 2: Create Space-Track.org Account

1. **Visit:** https://www.space-track.org/
2. **Click:** "Create Account" (top right)
3. **Complete Registration:**
   - Email address (use as username)
   - Password
   - Accept terms and conditions
4. **Verify email** (check spam folder)
5. **Login** to confirm access

### Step 3: Configure Credentials

#### Option A: Automatic Setup (Recommended)

Run this in MATLAB:

```matlab
config = Config();
% Creates credentials directory if needed
mkdir(config.credentialsPath)

% Edit this file with your credentials:
% credentialsPath/credentials.txt
```

#### Option B: Manual Setup

1. **Locate credentials directory:**
   ```matlab
   config = Config();
   disp(config.credentialsPath)
   ```

2. **Create file `credentials.txt`** in that directory with exactly 2 lines:
   ```
   your-email@example.com
   YourPassword123
   ```
   
   **Example:**
   ```
   john.smith@university.edu
   SecurePass456!
   ```

3. **Security:**
   - ⚠️ **NEVER commit credentials.txt to version control**
   - ⚠️ **NEVER share credentials with others**
   - Add to `.gitignore` if using Git:
     ```
     credentials.txt
     *.txt
     ```

### Step 4: Download Project Files

1. Create a working directory:
   ```bash
   mkdir SSA_Project
   cd SSA_Project
   ```

2. Place all `.m` files in this directory:
   - `main.m`
   - `config.m`
   - `getTLE.m`
   - `loadSatellites.m`
   - `collisionDetection.m`
   - `dashboard.m`
   - `helperFunctions.m`

3. Create `credentials.txt` (see Step 3 above)

### Step 5: Verify Installation

Run this quick test:

```matlab
% In MATLAB, navigate to SSA_Project directory
cd('/path/to/SSA_Project')

% Test configuration
config = Config();
fprintf('Configuration loaded: %s\n', config.outputDir);

% Test file locations
ls *.m  % Should show all function files
```

---

## Running the System

### Quick Start (5 minutes)

```matlab
% 1. Change to project directory
cd('/path/to/SSA_Project')

% 2. Run the system
main

% 3. Follow console output for progress
% 4. Interact with Satellite Scenario Viewer when it appears
% 5. View dashboard when complete
% 6. Check SSA_Results/ for exports
```

### What Happens During Execution

1. **Initialization (10 seconds)**
   - Load configuration
   - Check Space-Track credentials
   - Create output directory

2. **TLE Download (30-60 seconds)**
   - Query Space-Track.org API
   - Parse JSON response
   - Validate orbital elements
   - Output: ~1000-3000 active satellites

3. **Satellite Selection (5 seconds)**
   - Select high-interest satellites (ISS, Hubble, etc.)
   - OR use all satellites (configurable)
   - Filter by altitude, inclination, etc.

4. **Orbit Propagation (60-120 seconds)**
   - Create satellite scenario (24-hour analysis window)
   - Load satellites with SGP4 propagation
   - Propagate orbits at 1-minute resolution
   - Record positions and velocities
   - Output: 1440 time steps per satellite

5. **Collision Detection (30-90 seconds)**
   - Compare all satellite pairs
   - Calculate minimum distances
   - Compute risk scores
   - Identify collision events
   - Output: Collision and close approach events

6. **Visualization (10 seconds)**
   - Create 3D satellite scenario viewer
   - Display Earth and satellite trajectories
   - Allow interactive playback

7. **Export & Dashboard (20 seconds)**
   - Export results to CSV
   - Display dashboard with statistics
   - Save log file

**Total Runtime: 3-5 minutes for 50 satellites, 5-10 minutes for 100+ satellites**

### Console Output Example

```
================================================================================
SPACE SITUATIONAL AWARENESS SYSTEM (SSA) - Production Version 1.0
================================================================================

[INIT] Loading configuration...
[INIT] Created output directory: /home/user/MATLAB/SSA_Project/SSA_Results
[INIT] Log file: /home/user/MATLAB/SSA_Project/SSA_Results/SSA_log_20240115_143022.txt
[INIT] Configuration loaded successfully

[CRED] Checking Space-Track credentials...
[CRED] Credentials validated successfully

[TLE] Downloading latest TLE data from Space-Track.org...
[TLE] Query URL: https://www.space-track.org/api/query/class/tle_latest/DECAY/null/...
[TLE] Successfully downloaded TLE data
[TLE] Records received: 2847
[TLE] Successfully parsed 2847 satellites
[TLE] Validation complete: 2847 satellites passed validation

[SAT] Available satellites: 2847
[SAT] Selected 50 satellites of interest

[PROP] Creating satellite scenario...
[PROP] Loaded 50 satellites into scenario
[PROP] Propagating orbits for 24-hour period...
[PROP] 25% complete
[PROP] 50% complete
[PROP] 75% complete
[PROP] 100% complete
[PROP] Orbit propagation complete

[COLL] Performing collision detection analysis...
[COLL] Detected 0 potential collision events
[COLL] Detected 12 close approach events

[VIZ] Creating 3D visualization...
[VIZ] Satellite Scenario Viewer opened

[EXPORT] Exporting results to CSV files...
[EXPORT] Exported satellite position data
[EXPORT] Exported closest approach data

[DASH] Displaying system dashboard...

================================================================================
SYSTEM SUMMARY
================================================================================
Satellites analyzed:     50
Analysis period:         2024-01-15 14:30:22 to 2024-01-16 14:30:22
Time step:               60 seconds
Propagation steps:       1440
Collision events found:  0
Close approaches found:  12
Output directory:        /home/user/MATLAB/SSA_Project/SSA_Results
Log file:                /home/user/MATLAB/SSA_Project/SSA_Results/SSA_log_20240115_143022.txt
================================================================================
```

---

## Configuration

All parameters are in **`config.m`** (no need to edit other files):

### Analysis Time Period

```matlab
% In config.m Config class (read-only defaults)
analysisStartTime = now()      % Start time
analysisEndTime = now() + 1    % 24 hours later
timeStep = 60                  % 1 minute resolution (in seconds)
```

### Satellite Selection

```matlab
useAllSatellites = false       % false = high-interest only
maxSatellites = 50             % Max satellites to analyze (performance)
minSatellites = 10             % Min high-interest satellites
```

### Collision Detection Thresholds

```matlab
collisionThreshold = 1.0       % Critical collision (<1 km)
closeApproachThreshold = 10.0  % Close approach (<10 km)
riskScoreThreshold = 0.1       % Alert if risk > 10%
riskScoringMethod = 'hybrid'   % Options: 'distance', 'velocity', 'hybrid'
```

### Risk Scoring Weights

```matlab
riskWeightDistance = 0.6       % 60% based on distance
riskWeightVelocity = 0.4       % 40% based on impact velocity
maxSafeDistance = 100          % Distance where risk ~0%
```

### Space-Track API

```matlab
requestTimeout = 30            % API response timeout (seconds)
maxRetries = 3                 % Retry failed requests
retryDelay = 5                 % Delay between retries (exponential backoff)
```

### Output Configuration

```matlab
outputDir = fullfile(pwd(), 'SSA_Results')
exportCSV = true               % Export to CSV format
exportJSON = false             % Export to JSON format
exportPlots = true             % Generate plots
```

### Performance

```matlab
parallelization = false        % Parallel processing (requires Parallel Toolbox)
numWorkers = 4                 % Number of parallel workers
cacheData = true               % Cache TLE data locally
```

### Customization Examples

**Example 1: Analyze only 10 satellites (faster)**
```matlab
% In main.m, after line "config = Config();" add:
config.maxSatellites_override = 10;
```

**Example 2: Use stricter collision threshold**
```matlab
% In main.m, after "config = Config();" add:
config.collisionThreshold_override = 0.5;  % 500 meters
```

**Example 3: Analyze 48-hour period instead of 24**
```matlab
% In main.m, after "config = Config();" add:
config.analysisEndTime_override = now() + 2;  % 48 hours
```

**Example 4: Faster propagation (5-minute resolution)**
```matlab
config.timeStep_override = 300;  % 5 minutes in seconds
```

---

## Understanding the Output

### Console Logging

All output is:
1. **Printed to console** in real-time
2. **Saved to log file:** `SSA_Results/SSA_log_*.txt`

### Generated Files

#### `satellite_positions.csv`
- Every satellite's position at every time step
- Columns: Time, SatelliteName, X/Y/Z position (km), X/Y/Z velocity (km/s), Altitude (km)
- Use for: External analysis, visualization in other tools

**Sample:**
```
Time,SatelliteName,Position_X_km,Position_Y_km,Position_Z_km,...
2024-01-15 14:30:22,ISS,4172.123,5789.456,-1234.567,...
2024-01-15 14:31:22,ISS,4185.234,5802.567,-1250.678,...
```

#### `collision_events.csv`
- Only collision events where distance < 1 km
- Columns: Satellite1, Satellite2, Time, Distance (km), Risk Score (%), Relative Velocity (km/s)

**Sample:**
```
Satellite1,Satellite2,Time,Distance_km,RiskScore_Percent,RelativeVelocity_kms
ISS,Debris_2024A,2024-01-15 16:45:00,0.850,87.50,12.345
```

#### `closest_approaches.csv`
- All close approaches where distance < 10 km (including collisions)
- Same format as `collision_events.csv`

#### `summary_report.txt`
- Human-readable summary
- Analysis parameters, satellite statistics, top collision events

### Satellite Scenario Viewer

The 3D visualization shows:
- **Earth** (shaded sphere)
- **Satellite trajectories** (colored lines)
- **Ground stations** (optional)
- **Orbital information** (altitude, velocity display)

**Controls:**
- **Play/Pause:** Start/stop animation
- **Speed:** Adjust playback speed (100x by default)
- **Zoom:** Scroll wheel or drag
- **Pan:** Right-click drag
- **Rotate:** Left-click drag
- **Click satellite:** Show detailed information

### Dashboard

The dashboard displays 6 panels:
1. **System Status:** Summary statistics and current risk level
2. **Collision Timeline:** Time-series of collision events with risk scores
3. **Risk Distribution:** Histogram of risk scores
4. **Altitude Distribution:** Histogram of satellite altitudes
5. **High-Risk Events:** Table of top 10 collision/approach events
6. **Orbital Elements:** Scatter plot of inclination vs altitude

---

## Space-Track API Details

### Rate Limiting

**Limitation:** 120 requests per minute per user account

**Solution Implemented:**
- All active satellites downloaded in single query
- Retry logic with exponential backoff
- Session caching to avoid repeated authentication

### Query Endpoints Used

```
1. tle_latest
   - Gets the most recent TLE for each satellite
   - Filters: DECAY=null (active satellites only)
   - Format: JSON (more efficient than XML)
   
2. Returns fields:
   - OBJECT_NAME: Satellite name
   - NORAD_CAT_ID: NORAD catalog number
   - TLE_LINE1: First TLE line
   - TLE_LINE2: Second TLE line
```

### Data Quality Assurance

getTLE.m performs validation:
- ✅ Removes satellites with missing fields
- ✅ Validates orbital elements (inclination 0-180°, eccentricity < 1, etc.)
- ✅ Removes duplicates
- ✅ Sorts by NORAD ID for consistent ordering

### Offline Mode (Optional)

To use cached data without API access:

1. Save previous TLE download to `cached_tles.mat`
2. Modify `getTLE.m` to use cached data instead of API call

```matlab
% In getTLE.m, replace webread call with:
if isfile('cached_tles.mat')
    load('cached_tles.mat')
    tleResponse = cached_tleResponse;
else
    % Original webread call
end
```

---

## Collision Detection Explained

### Algorithm

For each pair of satellites (i, j):
1. **Calculate distance over time:**
   ```
   d(t) = ||pos_i(t) - pos_j(t)||
   ```

2. **Find closest approach:**
   ```
   t_closest = argmin d(t)
   d_min = min d(t)
   ```

3. **Calculate relative velocity:**
   ```
   v_rel = ||vel_i(t_closest) - vel_j(t_closest)||
   ```

4. **Compute risk score:**
   - **Distance component:** Exponential decay with distance
   - **Velocity component:** High impact velocity = higher risk
   - **Hybrid score:** Weighted combination

### Risk Scoring (Hybrid Method - Default)

```
risk_distance = exp(-(d_min²) / (2σ_d²))
risk_velocity = 1 - exp(-(v_rel²) / σ_v²)

risk_score = w_d × risk_distance + w_v × risk_velocity

where:
  σ_d = maxSafeDistance / 3 = 33 km (99.7% of risk within this distance)
  σ_v = 10 km/s (characteristic impact velocity)
  w_d = 0.6 (distance weight)
  w_v = 0.4 (velocity weight)
```

### Risk Score Interpretation

| Score | Meaning | Action |
|-------|---------|--------|
| 0.0 - 0.1 | Low risk | Monitor |
| 0.1 - 0.3 | Moderate risk | Alert |
| 0.3 - 0.7 | High risk | Warning |
| 0.7 - 1.0 | Critical | Emergency |

### Computational Complexity

- **Number of satellite pairs:** O(n²) where n = number of satellites
- **Distance calculations:** O(n² × m) where m = time steps
- **50 satellites:** ~1,225 pairs, ~50 seconds for collision detection
- **100 satellites:** ~4,950 pairs, ~200 seconds
- **200 satellites:** ~19,900 pairs, ~800 seconds

For large numbers, use parallelization or reduce time step resolution.

---

## Troubleshooting

### Issue: "Undefined function 'satelliteScenario'"

**Cause:** Aerospace Toolbox not installed

**Solution:**
```matlab
% In MATLAB Add-Ons, search for "Aerospace Toolbox"
% Or run: installer
```

### Issue: "Invalid username or password" (getTLE.m)

**Cause:** Space-Track credentials incorrect

**Solution:**
1. Verify credentials.txt file:
   ```matlab
   type credentials.txt  % Should show 2 lines
   ```
2. Test Space-Track login at https://www.space-track.org/
3. Recreate credentials.txt with correct credentials

### Issue: API timeout / "Failed to download TLE data"

**Cause:** Network connectivity or Space-Track server issue

**Solution:**
- Check internet connection
- Try again (includes automatic retry with exponential backoff)
- Verify Space-Track is accessible: ping space-track.org
- Contact Space-Track support if service is down

### Issue: "Out of memory" error

**Cause:** Too many satellites or large time resolution

**Solution:**
```matlab
% Reduce number of satellites:
config.maxSatellites_override = 20;

% Or increase time step:
config.timeStep_override = 300;  % 5 minutes instead of 1 minute

% Or reduce analysis period:
config.analysisEndTime_override = now() + 0.5;  % 12 hours instead of 24
```

### Issue: Satellite Scenario Viewer doesn't appear

**Cause:** Display issue or viewer already open

**Solution:**
```matlab
% Close existing viewer
close all

% Re-run main.m
main
```

### Issue: Dashboard figure is blank

**Cause:** Graphics rendering issue

**Solution:**
```matlab
% Try different renderer
set(gcf, 'Renderer', 'opengl')
```

---

## Performance Optimization

### For Fast Execution (< 2 minutes)

```matlab
config.maxSatellites_override = 20;      % 20 satellites
config.timeStep_override = 300;           % 5-minute resolution
config.analysisEndTime_override = now() + 0.5;  % 12 hours
config.parallelization_override = true;  % Enable parallel processing
```

### For Accuracy (30+ minutes)

```matlab
config.maxSatellites_override = 200;     % 200 satellites
config.timeStep_override = 30;           % 30-second resolution
config.analysisEndTime_override = now() + 3;  % 72 hours
config.parallelization_override = true;
```

### Memory Considerations

**Memory per satellite per time step:**
- ~200 bytes (position + velocity + altitude)

**For 50 satellites over 24 hours (1440 steps):**
- ~14.4 MB total
- No issue on modern systems

**For 500 satellites:**
- ~144 MB total
- Still manageable

**For 2000+ satellites:**
- >500 MB
- Consider parallel processing or time-series batching

---

## Advanced Usage

### Running Custom Analysis

```matlab
% Example: Analyze only Geostationary satellites (altititude ~36000 km)

config = Config();
config.maxSatellites_override = 50;

% Download TLEs
[username, password, ~] = setupCredentials(config);
tleData = getTLE(username, password, config);

% Filter geostationary (high altitude, low inclination)
geoTle = tleData(tleData.meanMotion < 2, :);  % Low mean motion
geoTle = geoTle(tleData.inclination < 10, :);  % Near-equatorial

% Run analysis on filtered satellites
% ... continue with loadSatellites, collisionDetection, etc.
```

### Scripting Repeated Analyses

```matlab
% analyze_multiple_periods.m - Run analysis for 7 consecutive days

results = {};

for day = 0:6
    fprintf('Analysis for Day %d...\n', day);
    
    config = Config();
    config.analysisStartTime_override = now() + day;
    config.analysisEndTime_override = now() + day + 1;
    
    % Run analysis...
    main
    
    % Save results
    results{day+1} = load('SSA_Results/collision_events.csv');
end

% Consolidate results...
```

### Integrating with External Tools

```matlab
% Read exported CSV in Python/R/Excel/ArcGIS

import pandas as pd

# Load satellite positions
positions = pd.read_csv('SSA_Results/satellite_positions.csv')

# Load collision events
collisions = pd.read_csv('SSA_Results/collision_events.csv')

# Filter high-risk events
high_risk = collisions[collisions['RiskScore_Percent'] > 50]

print(high_risk)
```

---

## System Limitations & Design Considerations

| Limitation | Impact | Mitigation |
|-----------|--------|-----------|
| SGP4 accuracy | Valid for ~7 days | Use updated TLEs daily |
| Rate limiting (120 req/min) | Can't query frequently | Download all satellites once |
| Debris tracking | No debris data from TLE API | Space-Track API doesn't provide detailed debris |
| Conjunction assessment | Simplified risk model | Use external CAM tools for operational use |
| Ground-truth validation | No real-time position verification | Compare against official tracking data |
| Parallel overhead | Small benefit for <100 satellites | Enable only for 200+ satellites |

---

## Citation & References

### Space-Track.org
- **URL:** https://www.space-track.org/
- **Documentation:** https://www.space-track.org/documentation.php
- **Data Source:** U.S. Space Force Space Surveillance System

### SGP4 Model
- Vallado, D. A., Crawford, P., Hujsak, R., & Kelso, T. S. (2006).
- "Revisiting Spacetrack Report #3: Rev 2"
- AIAA/AAS Astrodynamics Specialists Conference

### MATLAB Aerospace Toolbox
- https://www.mathworks.com/products/aerospace.html
- `help satelliteScenario`
- `help propagatorSGP4`

### Conjunction Assessment
- ESA Collision Risk Assessment: https://www.esa.int/Safety_and_Security
- NASA Orbital Debris Program Office

---

## License & Attribution

This Space Situational Awareness System is provided as-is for educational and hackathon purposes.

**Dependencies:**
- MATLAB (MathWorks)
- Aerospace Toolbox (MathWorks)
- Space-Track.org data (U.S. Space Force)

**Recommended Citation:**
```
Space Situational Awareness System v1.0
MATLAB-based Real-Time Orbital Collision Detection and Analysis
Retrieved from [your repository]
```

---

## Support & Contact

**For Issues:**
1. Check Troubleshooting section above
2. Verify credentials.txt is correctly configured
3. Review console log output for detailed error messages
4. Check Space-Track.org status: https://www.space-track.org/

**For Space-Track API Issues:**
- Contact: support@space-track.org
- Forums: Space-Track community

**For MATLAB/Aerospace Toolbox:**
- MATLAB Central: https://www.mathworks.com/matlabcentral/
- MathWorks Support: https://www.mathworks.com/support/

---

## Changelog

### Version 1.0 (2024-01-15)
- ✅ Initial production release
- ✅ Live Space-Track integration
- ✅ SGP4 propagation via Aerospace Toolbox
- ✅ Multi-satellite collision detection
- ✅ Real-time 3D visualization
- ✅ Dashboard with 6 analytics panels
- ✅ CSV export and logging
- ✅ Comprehensive error handling
- ✅ Complete documentation

---

## Quick Reference Card

```matlab
%% QUICK REFERENCE - Space Situational Awareness System

% 1. RUN COMPLETE SYSTEM
main

% 2. CUSTOMIZE ANALYSIS
config = Config();
config.maxSatellites_override = 100;
config.collisionThreshold_override = 0.5;

% 3. DOWNLOAD TLEs ONLY
config = Config();
[u,p,~] = setupCredentials(config);
tles = getTLE(u, p, config);

% 4. CREATE SCENARIO
sc = satelliteScenario(now, now+1, 60);
satArray = loadSatellites(sc, tles, config);

% 5. RUN COLLISION DETECTION
[coll, risks, approaches] = collisionDetection(satStates, config);

% 6. DISPLAY RESULTS
dashboard(satStates, coll, approaches, config, sc);

% 7. EXPORT RESULTS
exportResults(satStates, coll, approaches, config);
```

---

**Last Updated:** January 2024  
**Version:** 1.0  
**Status:** Production Ready ✅

---

For detailed technical specifications, see individual function headers in `.m` files.
