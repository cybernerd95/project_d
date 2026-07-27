% CONFIG Configuration class for Space Situational Awareness System
%
% This class defines all configurable parameters for the SSA system.
% Modify these values to customize system behavior without editing
% individual function files.
%
% USAGE:
%   config = Config();  % Create with defaults
%   config.maxSatellites = 100;  % Modify as needed
%
% Properties:
% Analysis Time Period:
%   analysisStartTime - Start time for orbital propagation (datenum)
%   analysisEndTime   - End time for orbital propagation (datenum)
%   timeStep          - Time step for propagation in seconds
%
% Satellite Selection:
%   useAllSatellites  - Boolean to use all available satellites
%   maxSatellites     - Maximum number of satellites to analyze
%   minSatellites     - Minimum number of high-interest satellites
%
% Collision Detection:
%   collisionThreshold       - Distance threshold for collision detection (km)
%   closeApproachThreshold   - Distance threshold for close approach (km)
%   riskScoreThreshold       - Risk score threshold for alerts
%   riskScoringMethod        - Method for calculating risk: 'distance', 'velocity', 'hybrid'
%
% Space-Track API:
%   spaceTrackAPIURL - Base URL for Space-Track API
%   credentialsPath  - Path where credentials.txt is stored
%   requestTimeout   - Timeout for API requests in seconds
%   maxRetries       - Maximum number of API retries
%   retryDelay       - Delay between API retries in seconds
%
% Visualization:
%   enableVisualization - Enable 3D satellite visualization
%   playbackSpeed      - Playback speed multiplier for animation
%   updateInterval     - Update interval for real-time tracking (seconds)
%
% Output:
%   outputDir         - Directory for exported results
%   exportCSV         - Export results to CSV format
%   exportJSON        - Export results to JSON format
%   exportPlots       - Generate and save plots
%
% Performance:
%   parallelization   - Enable parallel processing for collision detection
%   numWorkers        - Number of parallel workers
%   cacheData         - Cache TLE data locally
%
% Author: Space Situational Awareness Team
% Version: 2.0 (CORRECTED - Fixed property/getter conflicts)
classdef Config 
    properties (Constant)
        % ===== SPACE-TRACK API CONFIGURATION =====
        spaceTrackAPIURL = 'https://www.space-track.org/api/query'
        
        % ===== EARTH/ORBITAL PARAMETERS =====
        earthRadiusKm = 6371  % Earth radius in kilometers
        earthMu = 398600.4418  % Earth's gravitational parameter (km^3/s^2)
    end
    
    properties (SetAccess = public)
        % ===== ANALYSIS TIME PERIOD =====
        % 24-hour analysis window starting from current time
        analysisStartTime = now()  % Start time (now)
        analysisEndTime = now() + 1  % End time (24 hours from now)
        timeStep = 60  % Propagation time step in seconds (60s = 1 minute)
        
        % ===== SATELLITE SELECTION =====
        useAllSatellites = false  % Set to true to analyze all available satellites
        maxSatellites = 50  % Maximum satellites to analyze (for performance)
        minSatellites = 10  % Minimum high-interest satellites to include
        
        % ===== COLLISION DETECTION PARAMETERS =====
        collisionThreshold = 1.0  % Collision alarm threshold in km (risk of direct collision)
        closeApproachThreshold = 10.0  % Close approach threshold in km
        riskScoreThreshold = 0.1  % Risk score threshold for alerting (0-1 scale)
        riskScoringMethod = 'hybrid'  % Options: 'distance', 'velocity', 'hybrid'
        
        % ===== SPACE-TRACK API CONFIGURATION =====
        credentialsPath = pwd()  % Default to current working directory
        requestTimeout = 30  % Seconds to wait for API response
        maxRetries = 3  % Maximum retry attempts for failed API calls
        retryDelay = 5  % Seconds to wait between retries
        
        % ===== VISUALIZATION SETTINGS =====
        enableVisualization = true  % Enable 3D visualization
        playbackSpeed = 100  % Multiplier for animation playback speed
        updateInterval = 60  % Dashboard update interval in seconds
        
        % ===== OUTPUT CONFIGURATION =====
        outputDir = fullfile(pwd(), 'SSA_Results')  % Output directory for results
        exportCSV = true  % Export results to CSV
        exportJSON = false  % Export results to JSON
        exportPlots = true  % Generate and save plots
        
        % ===== PERFORMANCE OPTIMIZATION =====
        parallelization = false  % Enable parallel processing (requires Parallel Computing Toolbox)
        numWorkers = 4  % Number of parallel workers
        cacheData = true  % Cache TLE data locally
        
        % ===== RISK SCORING PARAMETERS =====
        riskWeightDistance = 0.6  % Weight for distance in risk calculation
        riskWeightVelocity = 0.4  % Weight for velocity in risk calculation
        maxSafeDistance = 100  % Distance beyond which risk is minimal (km)
    end
    
    methods
        function obj = Config()
            % CONFIG Constructor
            %
            % Creates a new Config object with all default parameters.
            % No parameters required.
            %
            % To override default times with current time:
            %   config = Config();
            %   config.analysisStartTime = now();
            %   config.analysisEndTime = now() + 1;
            
            % Validate all configuration parameters
            obj.validateConfiguration();
            
            fprintf('[CONFIG] Configuration object created successfully\n');
            fprintf('[CONFIG] Default analysis period: 24 hours\n');
            fprintf('[CONFIG] Default time step: %d seconds\n', obj.timeStep);
        end
        
        function validateConfiguration(obj)
            % VALIDATECONFIGURATION Validate all configuration parameters
            %
            % Checks that all configuration values are within valid ranges
            % and outputs warnings for suspicious values.
            
            % Validate time parameters
            if obj.timeStep < 1
                warning('Config:InvalidTimeStep', ...
                    'Time step is less than 1 second. Consider increasing for performance.');
            end
            
            if obj.timeStep > 3600
                warning('Config:InvalidTimeStep', ...
                    'Time step is very large (>1 hour). Accuracy may suffer.');
            end
            
            if obj.analysisStartTime >= obj.analysisEndTime
                warning('Config:InvalidTimeRange', ...
                    'Analysis start time is after end time.');
            end
            
            % Validate satellite parameters
            if obj.maxSatellites < 1
                warning('Config:InvalidSatelliteCount', ...
                    'maxSatellites is less than 1.');
            end
            
            if obj.maxSatellites > 5000
                warning('Config:LargeSatelliteCount', ...
                    'Analyzing >5000 satellites may cause performance issues.');
            end
            
            % Validate collision detection parameters
            if obj.collisionThreshold <= 0
                warning('Config:InvalidCollisionThreshold', ...
                    'Collision threshold should be positive.');
            end
            
            if obj.closeApproachThreshold < obj.collisionThreshold
                warning('Config:InvalidApproachThreshold', ...
                    'Close approach threshold should be >= collision threshold.');
            end
            
            if obj.riskScoreThreshold < 0 || obj.riskScoreThreshold > 1
                warning('Config:InvalidRiskThreshold', ...
                    'Risk score threshold should be between 0 and 1.');
            end
            
            % Validate API parameters
            if obj.requestTimeout < 5
                warning('Config:ShortTimeout', ...
                    'API request timeout is very short (<5s). May cause failures.');
            end
            
            if obj.maxRetries < 0
                warning('Config:InvalidRetries', ...
                    'Maximum retries should be non-negative.');
            end
            
            % Validate parallelization
            if obj.parallelization && obj.numWorkers < 1
                warning('Config:InvalidWorkers', ...
                    'Parallelization enabled but numWorkers < 1.');
            end
        end
        
        function summary = getSummary(obj)
            % GETSUMMARY Return a text summary of configuration
            %
            % Output:
            %   summary - String containing formatted configuration summary
            
            summary = sprintf(...
                ['CONFIGURATION SUMMARY\n' ...
                '======================\n\n' ...
                'Analysis Period: %s to %s\n' ...
                'Time Step: %d seconds\n' ...
                'Satellites to Analyze: %d (max)\n' ...
                'Collision Threshold: %.2f km\n' ...
                'Close Approach Threshold: %.2f km\n' ...
                'Risk Scoring Method: %s\n' ...
                'Parallelization: %s\n' ...
                'Output Directory: %s\n'], ...
                datetime(obj.analysisStartTime, 'ConvertFrom', 'datenum'), ...
                datetime(obj.analysisEndTime, 'ConvertFrom', 'datenum'), ...
                obj.timeStep, ...
                obj.maxSatellites, ...
                obj.collisionThreshold, ...
                obj.closeApproachThreshold, ...
                obj.riskScoringMethod, ...
                onoff(obj.parallelization), ...
                obj.outputDir);
        end
    end
end

%% HELPER FUNCTION
function str = onoff(bool)
    % ONOFF Convert boolean to 'On' or 'Off' string
    if bool
        str = 'On';
    else
        str = 'Off';
    end
end