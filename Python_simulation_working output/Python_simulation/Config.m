classdef Config
    % CONFIG Configuration class for Space Situational Awareness System
    %
    % Configurable parameters for SSA analysis
    
    properties (Constant)
        spaceTrackAPIURL = 'https://www.space-track.org/api/query'
        earthRadiusKm = 6371
        earthMu = 398600.4418
    end
    
    properties (SetAccess = public)
        % Analysis time period
        analysisStartTime = datetime('now')
        analysisEndTime = datetime('now') + hours(24)
        timeStep = 60  % seconds
        
        % Satellite selection
        useAllSatellites = false
        maxSatellites = 50
        minSatellites = 10
        
        % Collision detection
        collisionThreshold = 1.0  % km
        closeApproachThreshold = 10.0  % km
        riskScoreThreshold = 0.1
        riskScoringMethod = 'hybrid'
        
        % API configuration
        credentialsPath = pwd()
        requestTimeout = 30  % seconds
        maxRetries = 3
        retryDelay = 5  % seconds
        
        % Visualization
        enableVisualization = true
        playbackSpeed = 100
        updateInterval = 60  % seconds
        
        % Output
        outputDir = fullfile(pwd(), 'SSA_Results')
        exportCSV = true
        exportJSON = false
        exportPlots = true
        
        % Performance
        parallelization = false
        numWorkers = 4
        cacheData = true
        
        % Risk scoring
        riskWeightDistance = 0.6
        riskWeightVelocity = 0.4
        maxSafeDistance = 100  % km
    end
    
    methods
        function obj = Config()
            % CONFIG Constructor
            obj.validateConfiguration();
            fprintf('[CONFIG] Configuration object created successfully\n');
        end
        
        function validateConfiguration(obj)
            % VALIDATECONFIGURATION Validate configuration parameters
            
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
            
            if obj.collisionThreshold <= 0
                warning('Config:InvalidCollisionThreshold', ...
                    'Collision threshold should be positive.');
            end
            
            if obj.closeApproachThreshold < obj.collisionThreshold
                warning('Config:InvalidApproachThreshold', ...
                    'Close approach threshold should be >= collision threshold.');
            end
        end
        
        function summary = getSummary(obj)
            % GETSUMMARY Return configuration summary
            
            summary = sprintf(...
                ['CONFIGURATION SUMMARY\n' ...
                '======================\n\n' ...
                'Analysis Period: %s to %s\n' ...
                'Time Step: %d seconds\n' ...
                'Satellites to Analyze: %d (max)\n' ...
                'Collision Threshold: %.2f km\n' ...
                'Close Approach Threshold: %.2f km\n' ...
                'Risk Scoring Method: %s\n'], ...
                datetime(obj.analysisStartTime, 'ConvertFrom', 'datenum'), ...
                datetime(obj.analysisEndTime, 'ConvertFrom', 'datenum'), ...
                obj.timeStep, ...
                obj.maxSatellites, ...
                obj.collisionThreshold, ...
                obj.closeApproachThreshold, ...
                obj.riskScoringMethod);
        end
    end
end
