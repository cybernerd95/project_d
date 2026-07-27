%% SPACE SITUATIONAL AWARENESS SYSTEM (SSA) - MAIN ENTRY POINT
% Production version with Python-based Space-Track authentication
%
% FEATURES:
% - Live TLE data from Space-Track.org using Python session
% - SGP4 orbital propagation
% - 24-hour orbit prediction
% - Collision detection and risk assessment
% - Real-time 3D visualization
% - CSV export of results
%
% REQUIREMENTS:
% - MATLAB R2021a or later
% - Aerospace Toolbox
% - Python (for requests library)
%
% USAGE:
% 1. Create credentials.txt with Space-Track username/password
% 2. Run: main
%
% Author: Space Situational Awareness Team
% Version: 2.0 (Python-based authentication)

clear all
close all
clc

fprintf('\n');
fprintf('================================================================================\n');
fprintf('SPACE SITUATIONAL AWARENESS SYSTEM - Production Version 2.0\n');
fprintf('================================================================================\n');

% Load configuration
fprintf('\n[INIT] Loading configuration...\n');
config = Config();

% Set current time for analysis
config.analysisStartTime = datetime('now');
config.analysisEndTime = config.analysisStartTime + hours(24);

% Create output directory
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
    config.analysisStartTime, ...
    config.analysisEndTime);

%% Setup credentials
fprintf('\n[CRED] Loading Space-Track credentials...\n');
[username, password, isValid] = setupCredentials(config);

if ~isValid
    error(['Space-Track credentials invalid. Please create credentials.txt with:\n' ...
        'Line 1: your email\nLine 2: your password']);
end
fprintf('[CRED] Credentials loaded successfully\n');

%% Download TLE data
fprintf('\n[TLE] Downloading latest TLE data from Space-Track.org...\n');

try
    tleData = getTLE(username, password, config);
    
    if isempty(tleData)
        error('No TLE data retrieved');
    end
    
    fprintf('[TLE] Successfully downloaded %d satellite records\n', height(tleData));
    
catch ME
    fprintf('[ERROR] TLE retrieval failed: %s\n', ME.message);
    diary off
    rethrow(ME);
end

%% Select satellites
fprintf('\n[SAT] Available satellites: %d\n', height(tleData));

selectedSatellites = tleData(1:min(config.maxSatellites, height(tleData)), :);

fprintf('[SAT] Selected %d satellites\n', height(selectedSatellites));

if isempty(selectedSatellites)
    error('No satellites selected for analysis');
end

%% Load and propagate orbits
fprintf('\n[PROP] Creating satellite scenario...\n');

try
    sc = satelliteScenario(config.analysisStartTime, config.analysisEndTime, config.timeStep);
    satArray = loadSatellites(sc, selectedSatellites, config);
    
    fprintf('[PROP] Loaded %d satellites into scenario\n', length(satArray));
    fprintf('[PROP] Propagating orbits for 24-hour period...\n');
    
    % Create time array with proper spacing
    timeArray = config.analysisStartTime : seconds(config.timeStep) : config.analysisEndTime;
    
    if timeArray(end) < config.analysisEndTime
        timeArray = [timeArray, config.analysisEndTime];
    end
    
    numSteps = length(timeArray);
    fprintf('[PROP] Created time array with %d time steps\n', numSteps);
    
    % Preallocate arrays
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
            [satPos, satVel] = states(satArray(satIdx), timeArray(stepIdx));
            
            satStates(satIdx).position(stepIdx, :) = satPos;
            satStates(satIdx).velocity(stepIdx, :) = satVel;
            
            earthRadius = 6371;
            satStates(satIdx).altitude(stepIdx) = norm(satPos) - earthRadius;
        end
        
        if mod(stepIdx, ceil(numSteps/4)) == 0
            fprintf('[PROP] %.0f%% complete\n', 100*stepIdx/numSteps);
        end
    end
    
    fprintf('[PROP] Orbit propagation complete\n');
    
catch ME
    fprintf('[ERROR] Orbit propagation failed: %s\n', ME.message);
    diary off
    rethrow(ME);
end

%% Collision detection
fprintf('\n[COLL] Performing collision detection analysis...\n');

try
    [collisionEvents, riskScores, closestApproaches] = ...
        collisionDetection(satStates, config);
    
    fprintf('[COLL] Detected %d collision events\n', length(collisionEvents));
    fprintf('[COLL] Detected %d close approach events\n', length(closestApproaches));
    
catch ME
    fprintf('[ERROR] Collision detection failed: %s\n', ME.message);
    diary off
    rethrow(ME);
end

%% 3D Visualization
fprintf('\n[VIZ] Creating 3D visualization...\n');

try
    v = satelliteScenarioViewer(sc, 'Basemap', 'satellite');
    v.PlaybackSpeedMultiplier = 100;
    fprintf('[VIZ] Satellite Scenario Viewer opened\n');
    
catch ME
    fprintf('[WARNING] Visualization failed: %s\n', ME.message);
end

%% Display dashboard
fprintf('\n[DASH] Creating analysis dashboard...\n');

try
    dashboard(satStates, collisionEvents, closestApproaches, config, sc);
    fprintf('[DASH] Dashboard displayed successfully\n');
    
catch ME
    fprintf('[WARNING] Dashboard display failed: %s\n', ME.message);
end

%% Export results
fprintf('\n[EXPORT] Exporting results to CSV files...\n');

try
    exportResults(satStates, collisionEvents, closestApproaches, config);
    fprintf('[EXPORT] Results exported successfully\n');
    
catch ME
    fprintf('[WARNING] Export failed: %s\n', ME.message);
end

%% Finalize
fprintf('\n[FINAL] Analysis Complete!\n');
fprintf('[FINAL] Results saved to: %s\n', config.outputDir);
fprintf('[FINAL] Log file: %s\n', logFile);

diary off

%% Nested Functions

function [username, password, isValid] = setupCredentials(config)
    % SETUPCREDENTIALS Load and validate Space-Track.org credentials
    
    username = '';
    password = '';
    isValid = false;
    
    credFile = fullfile(config.credentialsPath, 'credentials.txt');
    
    if isfile(credFile)
        fprintf('[CRED] Credentials file found at: %s\n', credFile);
        
        try
            fid = fopen(credFile, 'r');
            lines = textscan(fid, '%s', 'Delimiter', '\n');
            fclose(fid);
            
            if length(lines{1}) >= 2
                username = strtrim(lines{1}{1});
                password = strtrim(lines{1}{2});
                isValid = true;
                fprintf('[CRED] Credentials loaded from file\n');
            end
            
        catch ME
            fprintf('[CRED] Error reading credentials file: %s\n', ME.message);
        end
    else
        fprintf('\n[CRED] No credentials file found at: %s\n', credFile);
        fprintf('[CRED] CREATE credentials.txt WITH:\n');
        fprintf('[CRED] Line 1: Your Space-Track username (email)\n');
        fprintf('[CRED] Line 2: Your Space-Track password\n');
        fprintf('[CRED] Save in: %s\n\n', config.credentialsPath);
    end
end

