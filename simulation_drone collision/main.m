%% SPACE SITUATIONAL AWARENESS SYSTEM (SSA)
% Main Entry Point - CORRECTED VERSION
%
% This is the primary script for a production-ready Space Situational Awareness
% System that integrates with Space-Track.org live data. The system performs
% orbital propagation, collision detection, and 3D visualization.
%
% FEATURES:
% - Live TLE data from Space-Track.org
% - SGP4 orbital propagation via MATLAB Aerospace Toolbox
% - 24-hour orbit prediction
% - Collision detection and risk assessment
% - Real-time 3D visualization using satelliteScenario
% - CSV export of results
% - Automated data refresh
% - Comprehensive error handling and logging
%
% REQUIREMENTS:
% - MATLAB R2021a or later
% - Aerospace Toolbox
% - MATLAB Online Student Version compatible
%
% USAGE:
% 1. Configure Space-Track credentials in credentials.txt (see setupCredentials())
% 2. Run main.m
% 3. Select satellites of interest when prompted
% 4. System automatically runs collision detection and displays dashboard
%
% Author: Space Situational Awareness Team
% Created: 2024
% Version: 1.1 (CORRECTED)

%% CLEAR ENVIRONMENT
clear all
close all
clc

%% INITIALIZE SYSTEM
fprintf('\n');
fprintf('================================================================================\n');
fprintf('SPACE SITUATIONAL AWARENESS SYSTEM (SSA) - Production Version 1.1 (CORRECTED)\n');
fprintf('================================================================================\n');

% Load configuration
fprintf('\n[INIT] Loading configuration...\n');
config = Config();

% Override with current time for dynamic analysis
config.analysisStartTime = now();
config.analysisEndTime = now() + 1;  % 24 hours

% Create output directory if needed
if ~exist(config.outputDir, 'dir')
    mkdir(config.outputDir);
    fprintf('[INIT] Created output directory: %s\n', config.outputDir);
end

% Initialize logging
logFile = fullfile(config.outputDir, sprintf('SSA_log_%s.txt', ...
    datetime('now', 'Format', 'yyyyMMdd_HHmmss')));
diary(logFile);
diary on

fprintf('[INIT] Log file: %s\n', logFile);
fprintf('[INIT] Configuration loaded successfully\n');
fprintf('[INIT] Analysis period: %s to %s\n', ...
    datetime(config.analysisStartTime, 'ConvertFrom', 'datenum'), ...
    datetime(config.analysisEndTime, 'ConvertFrom', 'datenum'));

%% SETUP SPACE-TRACK CREDENTIALS
fprintf('\n[CRED] Checking Space-Track credentials...\n');
[username, password, isValid] = setupCredentials(config);

if ~isValid
    error(['Space-Track credentials invalid. Please run setupCredentials(config) ' ...
        'to configure your credentials.']);
end
fprintf('[CRED] Credentials validated\n');

%% DOWNLOAD TLE DATA
fprintf('\n[TLE] Downloading latest TLE data from Space-Track.org...\n');

try
    % Get TLE data
    tleData = getTLE(username, password, config);
    
    if isempty(tleData)
        error('No TLE data retrieved. Please check your Space-Track credentials and network connection.');
    end
    
    fprintf('[TLE] Successfully downloaded %d satellite records\n', height(tleData));
    fprintf('[TLE] Data valid from: %s\n', tleData.epochDate(1));
    
catch ME
    fprintf('[ERROR] TLE retrieval failed: %s\n', ME.message);
    diary off
    rethrow(ME);
end

%% SELECT SATELLITES FOR ANALYSIS
fprintf('\n[SAT] Available satellites: %d\n', height(tleData));

% For hackathon, we can either:
% 1. Use all active satellites (filtered by config.maxSatellites)
% 2. Use predefined high-interest satellites
% 3. User selection (interactive)

if config.useAllSatellites
    selectedSatellites = tleData(1:min(config.maxSatellites, height(tleData)), :);
    fprintf('[SAT] Selected all available satellites (limited to %d)\n', config.maxSatellites);
else
    % Use predefined high-interest satellites
    selectedSatellites = selectInterestingSatellites(tleData, config);
    fprintf('[SAT] Selected %d satellites of interest\n', height(selectedSatellites));
end

if isempty(selectedSatellites)
    error('No satellites selected for analysis.');
end

%% LOAD AND PROPAGATE ORBITS
fprintf('\n[PROP] Creating satellite scenario...\n');

try
    % Create satellite scenario
    sc = satelliteScenario(config.analysisStartTime, config.analysisEndTime, config.timeStep);
    
    % Load satellites into scenario
    satArray = loadSatellites(sc, selectedSatellites, config);
    
    fprintf('[PROP] Loaded %d satellites into scenario\n', length(satArray));
    
    % Propagate orbits for 24 hours
    fprintf('[PROP] Propagating orbits for 24-hour period...\n');
    
    % ===== FIX 1: CORRECT TIME ARRAY CREATION =====
    % Create time array with proper spacing in DAYS
    % timeStep is in seconds, convert to days
    fprintf('[PROP] Calculating time array for propagation...\n');
    timeStep_days = config.timeStep / 86400;  % Convert seconds to days
    timeArray = config.analysisStartTime : timeStep_days : config.analysisEndTime;
    
    % Ensure end time is included
    if timeArray(end) < config.analysisEndTime
        timeArray = [timeArray, config.analysisEndTime];
    end
    
    numSteps = length(timeArray);
    fprintf('[PROP] Created time array with %d time steps\n', numSteps);
    fprintf('[PROP] Time span: %.4f days (%.1f hours)\n', ...
        config.analysisEndTime - config.analysisStartTime, ...
        (config.analysisEndTime - config.analysisStartTime) * 24);
    
    % Preallocate arrays for satellite states
    satStates = struct();
    for i = 1:length(satArray)
        satStates(i).name = satArray(i).Name;
        satStates(i).position = zeros(numSteps, 3);
        satStates(i).velocity = zeros(numSteps, 3);
        satStates(i).time = timeArray;
        satStates(i).altitude = zeros(numSteps, 1);
    end
    
    % Propagate and record states
    for stepIdx = 1:numSteps
        for satIdx = 1:length(satArray)
            % Get satellite position in ECI coordinates (km)
            [satPos, satVel] = states(satArray(satIdx), timeArray(stepIdx));
            
            satStates(satIdx).position(stepIdx, :) = satPos;
            satStates(satIdx).velocity(stepIdx, :) = satVel;
            
            % Calculate altitude (distance to Earth center - Earth radius)
            earthRadius = 6371; % km
            satStates(satIdx).altitude(stepIdx) = norm(satPos) - earthRadius;
        end
        
        % Progress indicator every 25% of analysis
        if mod(stepIdx, ceil(numSteps/4)) == 0
            fprintf('[PROP] %.0f%% complete\n', 100*stepIdx/numSteps);
        end
    end
    
    fprintf('[PROP] Orbit propagation complete\n');
    
catch ME
    fprintf('[ERROR] Orbit propagation failed: %s\n', ME.message);
    fprintf('[ERROR] Stack trace:\n');
    disp(ME.stack);
    diary off
    rethrow(ME);
end

%% COLLISION DETECTION
fprintf('\n[COLL] Performing collision detection analysis...\n');

try
    [collisionEvents, riskScores, closestApproaches] = ...
        collisionDetection(satStates, config);
    
    fprintf('[COLL] Detected %d potential collision events\n', length(collisionEvents));
    fprintf('[COLL] Detected %d close approach events\n', length(closestApproaches));
    
    % Display high-risk collisions
    if ~isempty(collisionEvents)
        fprintf('[COLL] HIGH RISK COLLISIONS:\n');
        for i = 1:min(5, length(collisionEvents))
            evt = collisionEvents(i);
            fprintf('[COLL]   %s <-> %s at %s (distance: %.3f km, risk: %.2f%%)\n', ...
                evt.satellite1, evt.satellite2, ...
                datetime(evt.time, 'ConvertFrom', 'datenum', 'Format', 'HH:mm:ss'), ...
                evt.minDistance, evt.riskScore*100);
        end
    end
    
catch ME
    fprintf('[ERROR] Collision detection failed: %s\n', ME.message);
    fprintf('[ERROR] Stack trace:\n');
    disp(ME.stack);
    diary off
    rethrow(ME);
end

%% 3D VISUALIZATION
fprintf('\n[VIZ] Creating 3D visualization...\n');

try
    % Create and display satellite scenario viewer
    v = satelliteScenarioViewer(sc, 'Basemap', 'satellite');
    
    % Configure viewer
    v.PlaybackSpeedMultiplier = 100; % Speed up playback
    
    fprintf('[VIZ] Satellite Scenario Viewer opened\n');
    fprintf('[VIZ] Use viewer controls to play, pause, and step through orbits\n');
    
catch ME
    fprintf('[WARNING] Visualization failed: %s\n', ME.message);
    fprintf('[WARNING] Continuing without 3D visualization\n');
end

%% DISPLAY DASHBOARD
fprintf('\n[DASH] Creating analysis dashboard...\n');

try
    % ===== FIX 2: PASS SATELLITESCENARIO TO DASHBOARD =====
    dashboard(satStates, collisionEvents, closestApproaches, config, sc);
    fprintf('[DASH] Dashboard displayed successfully\n');
    
catch ME
    fprintf('[WARNING] Dashboard display failed: %s\n', ME.message);
    fprintf('[WARNING] Continuing without dashboard\n');
end

%% EXPORT RESULTS
fprintf('\n[EXPORT] Exporting results to CSV files...\n');

try
    % ===== FIX 4: USE CONSISTENT EXPORT FUNCTIONS =====
    % Use the comprehensive export function from helperFunctions.m
    exportResults(satStates, collisionEvents, closestApproaches, config);
    fprintf('[EXPORT] Results exported successfully\n');
    
catch ME
    fprintf('[WARNING] Export failed: %s\n', ME.message);
    fprintf('[WARNING] Continuing without exports\n');
end

%% FINALIZE
fprintf('\n[FINAL] Analysis Complete!\n');
fprintf('[FINAL] Results saved to: %s\n', config.outputDir);
fprintf('[FINAL] Log file: %s\n', logFile);

diary off

%% ===== NESTED FUNCTIONS =====

%% NESTED FUNCTION: Setup Credentials
function [username, password, isValid] = setupCredentials(config)
    % SETUPCREDENTIALS Load and validate Space-Track.org credentials
    %
    % Credentials are stored in a credentials.txt file in the config.credentialsPath
    % Format: Line 1 = username, Line 2 = password
    %
    % Output:
    %   username - Space-Track username (email)
    %   password - Space-Track password
    %   isValid  - Boolean indicating if credentials are valid
    
    username = '';
    password = '';
    isValid = false;
    
    % Build credentials file path
    credFile = fullfile(config.credentialsPath, 'credentials.txt');
    
    if isfile(credFile)
        fprintf('[CRED] Credentials file found at: %s\n', credFile);
        
        try
            % Read credentials from file
            fid = fopen(credFile, 'r');
            lines = textscan(fid, '%s', 'Delimiter', '\n');
            fclose(fid);
            
            if length(lines{1}) >= 2
                username = strtrim(lines{1}{1});
                password = strtrim(lines{1}{2});
                
                % Validate by attempting a simple API call
                try
                    % Test authentication
                    options = weboptions('Timeout', 10, 'ContentType', 'json');
                    options.Username = username;
                    options.Password = password;
                    
                    % Try to query the TLE catalog (simplest endpoint, no data downloaded)
                    url = 'https://www.space-track.org/api/query/class/tle_latest/NORAD_CAT_ID/25544/format/json';
                    response = webread(url, options);
                    
                    isValid = true;
                    fprintf('[CRED] Credentials validated successfully\n');
                    
                catch
                    fprintf('[CRED] WARNING: Credentials file exists but validation failed\n');
                    fprintf('[CRED] Please verify your Space-Track credentials\n');
                    isValid = false;
                end
            end
        catch ME
            fprintf('[CRED] Error reading credentials file: %s\n', ME.message);
        end
    else
        % Guide user to create credentials file
        fprintf('\n[CRED] No credentials file found at: %s\n', credFile);
        fprintf('[CRED] INSTRUCTIONS TO SET UP CREDENTIALS:\n');
        fprintf('[CRED] 1. Create a free account at: https://www.space-track.org\n');
        fprintf('[CRED] 2. Navigate to the credentials directory: %s\n', config.credentialsPath);
        fprintf('[CRED] 3. Create a file named "credentials.txt" with TWO lines:\n');
        fprintf('[CRED]    Line 1: Your Space-Track username (email)\n');
        fprintf('[CRED]    Line 2: Your Space-Track password\n');
        fprintf('[CRED] 4. Save the file and run this script again\n');
        fprintf('[CRED] 5. SECURITY NOTE: Never commit credentials.txt to version control\n\n');
        
        % Try to create credentials directory if it doesn't exist
        if ~exist(config.credentialsPath, 'dir')
            mkdir(config.credentialsPath);
            fprintf('[CRED] Created credentials directory\n');
        end
        
        isValid = false;
    end
end

%% NESTED FUNCTION: Select Interesting Satellites
function selectedSats = selectInterestingSatellites(tleData, config)
    % SELECTINTERESTINGSATELLITES Select high-interest satellites
    %
    % Selects well-known, active satellites for analysis including:
    % - International Space Station (ISS)
    % - Hubble Space Telescope
    % - Active weather/reconnaissance satellites
    %
    % Input:
    %   tleData - Table of TLE data
    %   config  - Configuration object
    %
    % Output:
    %   selectedSats - Subset of tleData containing selected satellites
    
    % Define high-interest satellites by NORAD catalog ID or name
    interestingSatIDs = [
        25544   % ISS
        20580   % Hubble Space Telescope
        39084   % ISS Zarya
        37348   % GPS BIIA-11 (GPS satellite)
        38104   % Beidou G6
        41177   % Iridium NEXT
        28654   % Landsat 7
        40730   % GEOS 2
    ];
    
    % Find satellites matching interesting IDs
    selectedSats = table();
    
    for id = interestingSatIDs
        idx = find(tleData.noradId == id, 1);
        if ~isempty(idx)
            selectedSats = [selectedSats; tleData(idx, :)];
        end
    end
    
    % If not enough interesting satellites found, add more by altitude
    if height(selectedSats) < config.minSatellites
        % Add low-Earth orbit satellites (altitude < 2000 km)
        % These are typically more of interest for collision analysis
        altitudes = extractAltitude(tleData);
        [~, sortIdx] = sort(altitudes);
        
        additionalSats = tleData(sortIdx(1:min(config.minSatellites - height(selectedSats), ...
            height(tleData))), :);
        selectedSats = [selectedSats; additionalSats];
    end
    
    % Remove duplicates
    [~, uniqueIdx] = unique(selectedSats.satName);
    selectedSats = selectedSats(uniqueIdx, :);
end

%% NESTED FUNCTION: Extract Altitude from TLE
function altitudes = extractAltitude(tleData)
    % EXTRACTALTITUDE Extract orbital altitude from TLE data
    %
    % Input:
    %   tleData - Table of TLE data
    %
    % Output:
    %   altitudes - Vector of altitudes in km
    
    % Extract semi-major axis from mean motion (TLE line 2)
    % meanMotion = 2*pi / orbitalPeriod (in revolutions per day)
    % orbitalPeriod (in minutes) = 1440 / meanMotion
    
    meanMotions = tleData.meanMotion;
    earthRadius = 6371; % km
    
    % Calculate orbital period from mean motion
    orbitalPeriod = 1440 ./ meanMotions; % minutes
    
    % Use Kepler's third law: a^3 = mu * T^2 / (4*pi^2)
    % mu = 398600.4418 km^3/s^2 (Earth's gravitational parameter)
    mu = 398600.4418;
    T = orbitalPeriod * 60; % convert to seconds
    
    sma = (mu .* T.^2 ./ (4 * pi^2)).^(1/3); % semi-major axis in km
    
    % For circular orbit approximation: altitude = a - R_earth
    altitudes = sma - earthRadius;
    altitudes(altitudes < 0) = 0; % Handle invalid values
end