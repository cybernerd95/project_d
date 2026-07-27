# Space Situational Awareness System - Configuration Guide

This document provides detailed explanations for every configurable parameter in the SSA system.

## Configuration File Location

All settings are in **`config.m`** - a single configuration class with all tunable parameters.

No other files need to be edited for customization.

---

## How to Override Configuration

### Method 1: Edit config.m (Not Recommended)

The `Config` class has constant properties. Direct editing is not recommended.

### Method 2: Override in main.m (Recommended)

After `config = Config();` add override statements:

```matlab
% main.m (after line: config = Config();)
config = Config();

% Example overrides:
config.maxSatellites_override = 100;
config.collisionThreshold_override = 0.5;
config.analysisEndTime_override = now() + 2;

% Rest of main.m continues...
```

### Method 3: Create Wrapper Script

Create `my_analysis.m`:

```matlab
function my_analysis()
    % Custom analysis script
    
    config = Config();
    
    % Override parameters for this specific analysis
    config.maxSatellites_override = 75;
    config.useAllSatellites_override = false;
    config.collisionThreshold_override = 0.8;
    config.closeApproachThreshold_override = 15;
    config.parallelization_override = true;
    
    % Run main analysis...
    [username, password, isValid] = setupCredentials(config);
    tleData = getTLE(username, password, config);
    % ... continue ...
end
```

---

## Parameter Reference

### ANALYSIS TIME PERIOD

#### `analysisStartTime`
- **Type:** datenum
- **Default:** `now()` (current time)
- **Allowed Range:** Any valid MATLAB datenum
- **Description:** Start time for orbital propagation
- **Example:** Analysis begins at this time; current position is base point
- **Note:** SGP4 accuracy best within ±7 days of TLE epoch
- **Override:** `config.analysisStartTime_override = now() + 1;`

#### `analysisEndTime`
- **Type:** datenum
- **Default:** `now() + 1` (24 hours later)
- **Allowed Range:** Must be > analysisStartTime
- **Description:** End time for orbital propagation
- **Units:** MATLAB datenum (1 day = 1 unit)
- **Examples:**
  - `now() + 1` = 24 hours
  - `now() + 0.5` = 12 hours
  - `now() + 3` = 72 hours
- **Performance Impact:** Larger window = more computation
- **Override:** `config.analysisEndTime_override = now() + 2;`

#### `timeStep`
- **Type:** integer
- **Default:** `60` seconds
- **Allowed Range:** 1 to 3600 seconds
- **Recommended Range:** 30-300 seconds
- **Description:** Time resolution for orbit propagation
- **Tradeoff:** Smaller = more accurate but slower
- **Examples:**
  - 30 seconds: High accuracy, slow (2x slower than 60s)
  - 60 seconds: Balanced (default)
  - 300 seconds: Low accuracy, fast (5x faster)
  - 3600 seconds: Very fast, poor accuracy
- **Performance:** For N satellites, M time steps:
  - Operations: N × M distance calculations
  - 50 satellites, 1440 steps (24h @ 60s): ~72k calculations
  - 100 satellites, 1440 steps: ~144k calculations
- **Override:** `config.timeStep_override = 120;`

---

### SATELLITE SELECTION

#### `useAllSatellites`
- **Type:** logical (boolean)
- **Default:** `false`
- **Options:** `true` or `false`
- **Description:** Use all available satellites vs. select high-interest ones
- **When true:**
  - Analyzes all downloaded satellites (up to `maxSatellites` limit)
  - Includes debris, inactive, and low-importance objects
  - Much slower collision detection
  - For comprehensive space catalog analysis
- **When false (Recommended):**
  - Selects known high-interest satellites (ISS, Hubble, GPS, etc.)
  - Faster analysis
  - Better for hackathon/demonstration
- **High-Interest Satellites Included:**
  - ISS (NORAD 25544)
  - Hubble Space Telescope (NORAD 20580)
  - GPS constellation
  - Iridium satellite network
  - Geostationary weather satellites
- **Override:** `config.useAllSatellites_override = true;`

#### `maxSatellites`
- **Type:** integer
- **Default:** `50`
- **Allowed Range:** 1 to 5000
- **Description:** Maximum number of satellites to analyze
- **Performance Impact:**
  - Collision detection: O(N²) complexity
  - 10 satellites: ~45 pairs
  - 50 satellites: ~1,225 pairs
  - 100 satellites: ~4,950 pairs
  - 200 satellites: ~19,900 pairs
- **Recommended Settings:**
  - Quick demo: 10-20
  - Balanced: 50 (default)
  - Comprehensive: 100-200
  - Full catalog: 500-2000 (may require parallel processing)
- **Note:** Actual count depends on available satellites
- **Override:** `config.maxSatellites_override = 75;`

#### `minSatellites`
- **Type:** integer
- **Default:** `10`
- **Allowed Range:** 1 to maxSatellites
- **Description:** Minimum high-interest satellites to include when not using all
- **Usage:** When `useAllSatellites = false`, ensures minimum set of known objects
- **Override:** `config.minSatellites_override = 15;`

---

### COLLISION DETECTION PARAMETERS

#### `collisionThreshold`
- **Type:** double (float)
- **Default:** `1.0` km
- **Allowed Range:** 0.01 to 100 km
- **Description:** Distance threshold for collision alert
- **Safety Levels:**
  - 0.1 km (100 m): Ultra-conservative, many false alerts
  - 0.5 km (500 m): Conservative
  - 1.0 km (1000 m): Balanced (default, industry standard)
  - 2.0 km (2000 m): Permissive
  - 10 km: Very permissive
- **Physical Context:**
  - Typical satellite: ~3-20 m
  - 1 km = ~100-300x satellite size
  - Real-world conjunction assessment uses 1 km threshold
- **Override:** `config.collisionThreshold_override = 0.5;`

#### `closeApproachThreshold`
- **Type:** double (float)
- **Default:** `10.0` km
- **Allowed Range:** Must be ≥ collisionThreshold
- **Description:** Distance threshold for close approach warning
- **Typical Usage:**
  - Used for non-emergency warnings
  - Monitoring trend of potentially problematic approaches
  - Should be 2-20x larger than collision threshold
- **Recommended Settings:**
  - Conservative: 5 km
  - Balanced: 10 km (default)
  - Permissive: 20 km
- **Note:** closedApproachThreshold > collisionThreshold enforced
- **Override:** `config.closeApproachThreshold_override = 15;`

#### `riskScoreThreshold`
- **Type:** double (float, 0 to 1)
- **Default:** `0.1` (10%)
- **Allowed Range:** 0.0 to 1.0
- **Description:** Minimum risk score to generate alert
- **Risk Score Interpretation:**
  - 0.00-0.10: Low risk (green)
  - 0.10-0.30: Moderate risk (yellow)
  - 0.30-0.70: High risk (orange)
  - 0.70-1.00: Critical risk (red)
- **Recommended Settings:**
  - Alert on all events: 0.0
  - Conservative monitoring: 0.1 (default)
  - High alerts only: 0.5
  - Critical only: 0.7
- **Override:** `config.riskScoreThreshold_override = 0.2;`

#### `riskScoringMethod`
- **Type:** string
- **Default:** `'hybrid'`
- **Options:** `'distance'`, `'velocity'`, `'hybrid'`
- **Description:** Algorithm for computing collision risk

##### Distance-Based Scoring
```
risk = exp(-distance² / (2σ²))
where σ = maxSafeDistance / 3
```
- Focuses only on proximity
- Ignores impact velocity
- Simpler but less realistic

##### Velocity-Based Scoring
```
risk = 1 - exp(-relative_velocity² / σ²)
where σ = 10 km/s
```
- Focuses on kinetic energy
- Higher velocity = higher impact risk
- Ignores distance

##### Hybrid Scoring (Recommended)
```
risk = w_d × risk_distance + w_v × risk_velocity
where w_d = 0.6, w_v = 0.4
```
- Combines distance and velocity
- 60% weight to distance
- 40% weight to relative velocity
- Most realistic for conjunction assessment

- **Override:** `config.riskScoringMethod_override = 'distance';`

---

### SPACE-TRACK API CONFIGURATION

#### `spaceTrackAPIURL`
- **Type:** string (URL)
- **Default:** `'https://www.space-track.org/api/query'`
- **Description:** Base URL for Space-Track API
- **Note:** Usually no need to change
- **Endpoint Used:** `{URL}/class/tle_latest/DECAY/null/orderby/norad_cat_id/format/json`

#### `credentialsPath`
- **Type:** string (file path)
- **Default:** `pwd()` (current working directory)
- **Description:** Directory where `credentials.txt` is stored
- **Note:** MATLAB current directory by default
- **Manual Override Example:**
```matlab
config.credentialsPath_override = '/home/username/.ssh/credentials/';
```

#### `requestTimeout`
- **Type:** integer (seconds)
- **Default:** `30` seconds
- **Allowed Range:** 5 to 300 seconds
- **Description:** Maximum time to wait for API response
- **Behavior:**
  - If API takes longer than this, connection times out
  - Triggers automatic retry with exponential backoff
  - Too short: Premature timeouts on slow connections
  - Too long: Long waits if server unresponsive
- **Recommended Settings:**
  - Fast network: 15-20 seconds
  - Normal network: 30 seconds (default)
  - Slow network: 60 seconds
- **Override:** `config.requestTimeout_override = 45;`

#### `maxRetries`
- **Type:** integer
- **Default:** `3`
- **Allowed Range:** 0 to 10
- **Description:** Number of retry attempts for failed API requests
- **Behavior:**
  - If request fails, wait `retryDelay` seconds
  - Retry up to `maxRetries` times
  - Final failure throws error
- **Exponential Backoff:**
  - Attempt 1: Immediate
  - Attempt 2: Wait 5 seconds
  - Attempt 3: Wait 10 seconds
  - Attempt 4: Wait 15 seconds
- **Override:** `config.maxRetries_override = 5;`

#### `retryDelay`
- **Type:** integer (seconds)
- **Default:** `5` seconds
- **Allowed Range:** 1 to 60 seconds
- **Description:** Base delay between retry attempts (multiplied by attempt number)
- **Examples:**
  - Attempt 1 fails: retry after 5 seconds
  - Attempt 2 fails: retry after 10 seconds
  - Attempt 3 fails: retry after 15 seconds
- **Override:** `config.retryDelay_override = 10;`

---

### VISUALIZATION SETTINGS

#### `enableVisualization`
- **Type:** logical (boolean)
- **Default:** `true`
- **Description:** Enable/disable 3D satellite visualization
- **When True:**
  - Opens Satellite Scenario Viewer
  - Shows Earth, orbits, satellites
  - Interactive playback and zooming
- **When False:**
  - Skips visualization (faster)
  - Useful for batch processing or headless operation
- **Override:** `config.enableVisualization_override = false;`

#### `playbackSpeed`
- **Type:** integer (multiplier)
- **Default:** `100`
- **Allowed Range:** 1 to 10000
- **Description:** Animation playback speed multiplier
- **Examples:**
  - 1: Real-time (very slow)
  - 10: 10x faster
  - 100: 100x faster (default)
  - 1000: 1000x faster (used only with viewer)
- **Note:** Used in Satellite Scenario Viewer
- **Override:** `config.playbackSpeed_override = 500;`

#### `updateInterval`
- **Type:** integer (seconds)
- **Default:** `60` seconds
- **Description:** Dashboard update interval for real-time tracking
- **Note:** Not used in batch mode; intended for future live dashboard feature
- **Override:** `config.updateInterval_override = 30;`

---

### OUTPUT CONFIGURATION

#### `outputDir`
- **Type:** string (file path)
- **Default:** `fullfile(pwd(), 'SSA_Results')`
- **Description:** Directory where all results are saved
- **Contents:**
  - `satellite_positions.csv`
  - `collision_events.csv`
  - `closest_approaches.csv`
  - `summary_report.txt`
  - `SSA_log_*.txt`
- **Automatic Creation:** Directory created if doesn't exist
- **Custom Example:**
```matlab
config.outputDir_override = '/tmp/ssa_analysis_20240115';
```

#### `exportCSV`
- **Type:** logical (boolean)
- **Default:** `true`
- **Description:** Export results to CSV files
- **Files Generated:**
  - `satellite_positions.csv`: All satellite positions over time
  - `collision_events.csv`: Collision events only
  - `closest_approaches.csv`: All close approaches
- **Override:** `config.exportCSV_override = false;`

#### `exportJSON`
- **Type:** logical (boolean)
- **Default:** `false`
- **Description:** Export results to JSON format (future feature)
- **Note:** Currently not implemented; reserved for future enhancement
- **Override:** `config.exportJSON_override = true;`

#### `exportPlots`
- **Type:** logical (boolean)
- **Default:** `true`
- **Description:** Generate and save plots
- **Currently Generates:**
  - Dashboard figure (6-panel display)
  - Saved as PNG/PDF in output directory
- **Override:** `config.exportPlots_override = false;`

---

### PERFORMANCE OPTIMIZATION

#### `parallelization`
- **Type:** logical (boolean)
- **Default:** `false`
- **Description:** Enable parallel processing for collision detection
- **Requirements:**
  - Parallel Computing Toolbox installed
  - Multi-core processor
  - `numWorkers` MATLAB pool size
- **Performance Benefit:**
  - 2 cores: ~1.8x faster
  - 4 cores: ~3.5x faster
  - 8 cores: ~6.5x faster (diminishing returns)
- **Overhead:**
  - For <100 satellites: Overhead exceeds benefit
  - For 100-500 satellites: Modest benefit (20-30%)
  - For 500+ satellites: Major benefit (3-7x)
- **Override:** `config.parallelization_override = true;`

#### `numWorkers`
- **Type:** integer
- **Default:** `4`
- **Allowed Range:** 1 to number of CPU cores
- **Description:** Number of parallel workers
- **Typical System:**
  - Laptop: 2-4 cores
  - Workstation: 8-16 cores
  - High-end: 32+ cores
- **Recommendation:** Set to `maxNumCompThreads()` - 1
- **Override:** `config.numWorkers_override = 6;`

#### `cacheData`
- **Type:** logical (boolean)
- **Default:** `true`
- **Description:** Cache TLE data locally between runs
- **Behavior:**
  - First run: Downloads from Space-Track
  - Subsequent runs: Uses cached data if same day
  - Automatic refresh if TLE epoch changes
- **Disk Usage:** ~50-100 KB for full TLE set
- **Note:** Reduces API calls and speeds up repeated analyses
- **Override:** `config.cacheData_override = false;`

---

### EARTH/ORBITAL PARAMETERS (Read-Only)

#### `earthRadiusKm`
- **Type:** double
- **Value:** `6371` km
- **Description:** Mean Earth radius
- **Note:** Used for altitude calculations
- **Not Recommended to Change:** Part of WGS84 standard

#### `earthMu`
- **Type:** double
- **Value:** `398600.4418` km³/s²
- **Description:** Earth's standard gravitational parameter
- **Note:** Used in Kepler's equations
- **Not Recommended to Change:** Fundamental constant

---

### RISK SCORING PARAMETERS (Read-Only)

#### `riskWeightDistance`
- **Type:** double (0 to 1)
- **Value:** `0.6`
- **Description:** Weight of distance component in hybrid risk scoring
- **Formula:** `w_distance × risk_distance + w_velocity × risk_velocity`
- **Default:** 60% based on distance, 40% based on velocity
- **Edit in config.m if:** You want to emphasize distance or velocity differently

#### `riskWeightVelocity`
- **Type:** double (0 to 1)
- **Value:** `0.4`
- **Description:** Weight of velocity component in hybrid risk scoring
- **Note:** `riskWeightDistance + riskWeightVelocity` should equal 1.0

#### `maxSafeDistance`
- **Type:** double
- **Value:** `100` km
- **Description:** Distance beyond which risk approaches zero
- **Calculation:** 99.7% of risk occurs within this distance
- **Used in:** Gaussian distribution for distance-based risk

---

## Configuration Scenarios

### Scenario 1: Quick Demo (2 minutes)

```matlab
config = Config();
config.maxSatellites_override = 10;
config.timeStep_override = 300;           % 5-minute resolution
config.analysisEndTime_override = now() + 0.5;  % 12 hours only
```

**Result:** Fast analysis of 10 satellites over 12 hours with 5-minute resolution

### Scenario 2: Detailed LEO Analysis (30 minutes)

```matlab
config = Config();
config.maxSatellites_override = 100;
config.timeStep_override = 30;            % 30-second resolution
config.analysisEndTime_override = now() + 1;   % 24 hours
config.parallelization_override = true;
```

**Result:** High-accuracy analysis of 100 satellites with detailed collision detection

### Scenario 3: Conservative Safety Assessment (1 hour)

```matlab
config = Config();
config.maxSatellites_override = 200;
config.collisionThreshold_override = 0.5;     % 500 meters
config.closeApproachThreshold_override = 5;   % 5 km
config.timeStep_override = 30;
config.parallelization_override = true;
config.numWorkers_override = 8;
```

**Result:** Conservative approach detecting potential problems at 500 m and 5 km thresholds

### Scenario 4: Full Catalog Analysis (Multiple hours)

```matlab
config = Config();
config.useAllSatellites_override = true;
config.maxSatellites_override = 5000;     % All available
config.timeStep_override = 600;           % 10-minute resolution
config.analysisEndTime_override = now() + 0.25;  % 6 hours only
config.parallelization_override = true;
config.numWorkers_override = 16;
```

**Result:** Comprehensive analysis of entire satellite catalog

---

## Configuration Validation

The system automatically validates all parameters on startup:

```matlab
config.validateConfiguration()
```

**Checks Performed:**
- Time step not too small (<1 second)
- Time step not too large (>1 hour)
- Analysis period valid (start < end)
- Satellite counts positive
- Thresholds within bounds
- Risk weights sum to 1.0
- API timeout reasonable
- Worker count positive

**Warnings Generated:**
- If settings may cause issues
- If performance may be degraded
- If unusual combinations detected

---

## Troubleshooting Configuration

### Problem: "Out of Memory" Error

**Solution:** Reduce analysis complexity
```matlab
config.maxSatellites_override = 30;       % Fewer satellites
config.timeStep_override = 600;           % Coarser resolution (10 min)
config.analysisEndTime_override = now() + 0.5;  % Shorter window (12 h)
```

### Problem: "Collision Detection Too Slow"

**Solution 1:** Reduce satellites or time window
```matlab
config.maxSatellites_override = 25;
```

**Solution 2:** Enable parallel processing
```matlab
config.parallelization_override = true;
config.numWorkers_override = 4;
```

**Solution 3:** Reduce analysis period
```matlab
config.analysisEndTime_override = now() + 0.5;  % 12 hours instead of 24
```

### Problem: "Too Many False Alarms"

**Solution:** Increase risk thresholds
```matlab
config.collisionThreshold_override = 2.0;       % 2 km instead of 1 km
config.closeApproachThreshold_override = 20;    % 20 km instead of 10 km
config.riskScoreThreshold_override = 0.3;       % 30% risk instead of 10%
```

### Problem: "Missing Important Satellites"

**Solution:** Use all satellites and increase limit
```matlab
config.useAllSatellites_override = true;
config.maxSatellites_override = 500;
```

---

## Summary Table

| Parameter | Type | Default | Range | Impact |
|-----------|------|---------|-------|--------|
| analysisStartTime | datenum | now() | any | Scenario start |
| analysisEndTime | datenum | now()+1 | >start | Analysis window |
| timeStep | int | 60 s | 1-3600 | Accuracy vs speed |
| useAllSatellites | bool | false | T/F | Scope |
| maxSatellites | int | 50 | 1-5000 | Computation |
| collisionThreshold | double | 1.0 km | 0.01-100 | Alert sensitivity |
| closeApproachThreshold | double | 10.0 km | ≥collision | Warning range |
| riskScoreThreshold | double | 0.1 | 0-1 | Minimum alert level |
| parallelization | bool | false | T/F | Speed |

---

For more information, see main documentation in `README.md`.
