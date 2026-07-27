%% HELPER FUNCTIONS FOR SPACE SITUATIONAL AWARENESS SYSTEM
% This file contains utility functions used throughout the SSA system
%
% Functions included:
% - predictOrbit: Predict satellite position at a future time
% - calculateClosestApproach: Find closest approach between two satellites
% - orbitalPeriod: Calculate orbital period from semi-major axis
% - eccentricityToTrueAnomaly: Convert mean anomaly to true anomaly
% - formatDateTime: Format datenum as readable string
% - exportResults: Export all results to specified formats

%% FUNCTION 1: Predict Orbit
function [futurePos, futureVel] = predictOrbit(satState, futureTime)
    % PREDICTEORBIT Predict satellite position at a future time
    %
    % Uses the recorded orbital state data to interpolate position at a
    % time point beyond the current analysis window (linear extrapolation).
    %
    % INPUT:
    %   satState   - Structure with satellite state data:
    %       .time     - Time array (datenum)
    %       .position - (N x 3) position data (km)
    %       .velocity - (N x 3) velocity data (km/s)
    %   futureTime - Time for prediction (datenum)
    %
    % OUTPUT:
    %   futurePos - Predicted position at futureTime (3 x 1 km)
    %   futureVel - Predicted velocity at futureTime (3 x 1 km/s)
    %
    % Note: Extrapolation beyond the analyzed time period uses linear
    % approximation based on the last few data points. Accuracy decreases
    % with prediction time.
    
    % Get time extent of data
    t_data = satState.time;
    t_start = t_data(1);
    t_end = t_data(end);
    
    % Validate future time
    if futureTime < t_start
        warning('predictOrbit:PastTime', 'Future time is before analysis start. Using first time point.');
        futurePos = satState.position(1, :)';
        futureVel = satState.velocity(1, :)';
        return;
    end
    
    % If within data range, interpolate
    if futureTime <= t_end
        % Interpolate within the analysis window
        futurePos = interp1(t_data, satState.position, futureTime, 'spline')';
        futureVel = interp1(t_data, satState.velocity, futureTime, 'spline')';
    else
        % Extrapolate beyond analysis window
        % Use last two points to estimate velocity trend
        dt = (t_data(end) - t_data(end-1)) * 86400; % Convert to seconds
        
        % Linear extrapolation
        timeAhead = (futureTime - t_end) * 86400; % Seconds ahead
        
        futurePos = (satState.position(end, :) + ...
                     satState.velocity(end, :) * timeAhead)';
        futureVel = satState.velocity(end, :)';
    end
    
end

%% FUNCTION 2: Calculate Closest Approach
function [minDist, minTime, relVel] = calculateClosestApproach(sat1State, sat2State, timeArray)
    % CALCULATECLOSESTAPPROACH Find closest approach between two satellites
    %
    % Analyzes the full trajectories of two satellites over the provided
    % time array to find the time and distance of closest approach.
    %
    % INPUT:
    %   sat1State  - Structure with first satellite state data
    %   sat2State  - Structure with second satellite state data
    %   timeArray  - Optional time array for evaluation (defaults to sat1State.time)
    %
    % OUTPUT:
    %   minDist    - Minimum distance (km)
    %   minTime    - Time of closest approach (datenum)
    %   relVel     - Relative velocity at closest approach (km/s)
    %
    % USAGE:
    %   [minDist, minTime, relVel] = calculateClosestApproach(sat1, sat2);
    
    if ~exist('timeArray', 'var') || isempty(timeArray)
        timeArray = sat1State.time;
    end
    
    % Calculate distances over entire time array
    pos1 = sat1State.position;
    pos2 = sat2State.position;
    
    % Use interpolation if time arrays differ
    if length(timeArray) ~= length(sat1State.time)
        pos1 = interp1(sat1State.time, pos1, timeArray, 'spline');
        pos2 = interp1(sat2State.time, pos2, timeArray, 'spline');
    end
    
    distances = sqrt(sum((pos1 - pos2).^2, 2));
    [minDist, minIdx] = min(distances);
    minTime = timeArray(minIdx);
    
    % Calculate relative velocity at closest approach
    vel1 = interp1(sat1State.time, sat1State.velocity, minTime, 'spline');
    vel2 = interp1(sat2State.time, sat2State.velocity, minTime, 'spline');
    relVel = norm(vel1 - vel2);
    
end

%% FUNCTION 3: Calculate Orbital Period
function T = orbitalPeriod(semiMajorAxis)
    % ORBITALPERIOD Calculate orbital period from semi-major axis
    %
    % Uses Kepler's third law to calculate orbital period.
    % T = 2π√(a³/μ)
    %
    % INPUT:
    %   semiMajorAxis - Semi-major axis (km)
    %
    % OUTPUT:
    %   T - Orbital period (minutes)
    
    mu = 398600.4418; % Earth's gravitational parameter (km³/s²)
    
    T_seconds = 2 * pi * sqrt((semiMajorAxis^3) / mu);
    T = T_seconds / 60; % Convert to minutes
    
end

%% FUNCTION 4: Eccentric Anomaly to True Anomaly
function nu = eccentricityToTrueAnomaly(E, e)
    % ECCENTRICITYTOTRUEANLMALY Convert eccentric anomaly to true anomaly
    %
    % Uses the relationship:
    % tan(ν/2) = √((1+e)/(1-e)) × tan(E/2)
    %
    % INPUT:
    %   E - Eccentric anomaly (radians)
    %   e - Eccentricity (0 to 1)
    %
    % OUTPUT:
    %   nu - True anomaly (radians, 0 to 2π)
    
    nu = 2 * atan2(sqrt(1 + e) * sin(E/2), sqrt(1 - e) * cos(E/2));
    
    % Ensure output is in [0, 2π]
    nu = mod(nu, 2*pi);
    
end

%% FUNCTION 5: Mean Anomaly to True Anomaly (Kepler Equation)
function nu = meanAnomalyToTrueAnomaly(M, e)
    % MEANANOMALYTOTRUEANOMALY Convert mean anomaly to true anomaly
    %
    % Solves Kepler's equation M = E - e*sin(E) using Newton-Raphson method
    % Then converts eccentric anomaly to true anomaly.
    %
    % INPUT:
    %   M  - Mean anomaly (radians, 0 to 2π)
    %   e  - Eccentricity (0 to 1)
    %
    % OUTPUT:
    %   nu - True anomaly (radians, 0 to 2π)
    
    % Solve Kepler's equation using Newton-Raphson
    E = M; % Initial guess
    tolerance = 1e-8;
    maxIterations = 10;
    
    for iter = 1:maxIterations
        f = E - e * sin(E) - M;
        fprime = 1 - e * cos(E);
        
        if abs(fprime) < 1e-10
            break;
        end
        
        E_new = E - f / fprime;
        
        if abs(E_new - E) < tolerance
            E = E_new;
            break;
        end
        
        E = E_new;
    end
    
    % Convert eccentric anomaly to true anomaly
    nu = eccentricityToTrueAnomaly(E, e);
    
end

%% FUNCTION 6: Format DateTime
function dateStr = formatDateTime(datenum_val, format)
    % FORMATDATETIME Convert datenum to formatted string
    %
    % INPUT:
    %   datenum_val - Time value in MATLAB datenum format
    %   format      - Format string (optional, defaults to 'yyyy-MM-dd HH:mm:ss')
    %
    % OUTPUT:
    %   dateStr - Formatted date string
    
    if ~exist('format', 'var') || isempty(format)
        format = 'yyyy-MM-dd HH:mm:ss';
    end
    
    dt = datetime(datenum_val, 'ConvertFrom', 'datenum');
    dateStr = char(dt.Format(format));
    
end

%% FUNCTION 7: Export Results (Comprehensive)
function exportResults(satStates, collisionEvents, closestApproaches, config)
    % EXPORTRESULTS Export all analysis results to multiple formats
    %
    % Exports results as:
    % - CSV files (satellite positions, collision events, close approaches)
    % - JSON files (structured data)
    % - PDF report (summary)
    %
    % INPUT:
    %   satStates       - Structure array of satellite states
    %   collisionEvents - Collision event structure array
    %   closestApproaches - Close approach structure array
    %   config          - Configuration object
    
    fprintf('[export] Exporting results...\n');
    
    % Create output directory if needed
    if ~exist(config.outputDir, 'dir')
        mkdir(config.outputDir);
    end
    
    % Export satellite positions to CSV
    if config.exportCSV
        exportSatellitePositionsCSV(satStates, config);
        
        if ~isempty(collisionEvents)
            exportCollisionEventsCSV(collisionEvents, config);
        end
        
        if ~isempty(closestApproaches)
            exportClosestApproachesCSV(closestApproaches, config);
        end
    end
    
    % Export summary statistics
    exportSummaryReport(satStates, collisionEvents, closestApproaches, config);
    
    fprintf('[export] Results exported to: %s\n', config.outputDir);
    
end

%% HELPER: Export Satellite Positions CSV
function exportSatellitePositionsCSV(satStates, config)
    % Export satellite positions to CSV
    
    outputFile = fullfile(config.outputDir, 'satellite_positions.csv');
    
    fid = fopen(outputFile, 'w');
    fprintf(fid, 'Time,SatelliteName,Position_X_km,Position_Y_km,Position_Z_km,');
    fprintf(fid, 'Velocity_X_kms,Velocity_Y_kms,Velocity_Z_kms,Altitude_km\n');
    
    for i = 1:length(satStates)
        satState = satStates(i);
        times = satState.time;
        
        for t = 1:length(times)
            timeStr = datestr(times(t), 'yyyy-mm-dd HH:MM:SS');
            fprintf(fid, '%s,%s,', timeStr, satState.name);
            fprintf(fid, '%.6f,%.6f,%.6f,', satState.position(t, 1), ...
                satState.position(t, 2), satState.position(t, 3));
            fprintf(fid, '%.6f,%.6f,%.6f,', satState.velocity(t, 1), ...
                satState.velocity(t, 2), satState.velocity(t, 3));
            fprintf(fid, '%.6f\n', satState.altitude(t));
        end
    end
    
    fclose(fid);
    fprintf('[export] Satellite positions saved to: %s\n', outputFile);
    
end

%% HELPER: Export Collision Events CSV
function exportCollisionEventsCSV(collisionEvents, config)
    % Export collision events to CSV
    
    outputFile = fullfile(config.outputDir, 'collision_events.csv');
    
    fid = fopen(outputFile, 'w');
    fprintf(fid, 'Satellite1,Satellite2,Time,Distance_km,RiskScore_Percent,RelativeVelocity_kms\n');
    
    for i = 1:length(collisionEvents)
        evt = collisionEvents(i);
        timeStr = datestr(evt.time, 'yyyy-mm-dd HH:MM:SS');
        fprintf(fid, '%s,%s,%s,%.6f,%.2f,%.6f\n', evt.satellite1, evt.satellite2, ...
            timeStr, evt.minDistance, evt.riskScore * 100, evt.relativeVel);
    end
    
    fclose(fid);
    fprintf('[export] Collision events saved to: %s\n', outputFile);
    
end

%% HELPER: Export Closest Approaches CSV
function exportClosestApproachesCSV(closestApproaches, config)
    % Export closest approaches to CSV
    
    outputFile = fullfile(config.outputDir, 'closest_approaches.csv');
    
    fid = fopen(outputFile, 'w');
    fprintf(fid, 'Satellite1,Satellite2,Time,Distance_km,RiskScore_Percent\n');
    
    for i = 1:length(closestApproaches)
        approach = closestApproaches(i);
        timeStr = datestr(approach.time, 'yyyy-mm-dd HH:MM:SS');
        fprintf(fid, '%s,%s,%s,%.6f,%.2f\n', approach.satellite1, approach.satellite2, ...
            timeStr, approach.distance, approach.riskScore * 100);
    end
    
    fclose(fid);
    fprintf('[export] Closest approaches saved to: %s\n', outputFile);
    
end

%% HELPER: Export Summary Report
function exportSummaryReport(satStates, collisionEvents, closestApproaches, config)
    % Export summary statistics report
    
    outputFile = fullfile(config.outputDir, 'summary_report.txt');
    
    fid = fopen(outputFile, 'w');
    
    fprintf(fid, 'SPACE SITUATIONAL AWARENESS SYSTEM - SUMMARY REPORT\n');
    fprintf(fid, '====================================================\n\n');
    
    fprintf(fid, 'ANALYSIS PARAMETERS\n');
    fprintf(fid, 'Analysis Period: %s to %s\n', ...
        datestr(config.analysisStartTime, 'yyyy-mm-dd HH:MM:SS'), ...
        datestr(config.analysisEndTime, 'yyyy-mm-dd HH:MM:SS'));
    fprintf(fid, 'Time Resolution: %d seconds\n', config.timeStep);
    fprintf(fid, 'Collision Threshold: %.2f km\n', config.collisionThreshold);
    fprintf(fid, 'Close Approach Threshold: %.2f km\n', config.closeApproachThreshold);
    fprintf(fid, 'Risk Scoring Method: %s\n\n', config.riskScoringMethod);
    
    fprintf(fid, 'SATELLITE STATISTICS\n');
    fprintf(fid, 'Total Satellites Analyzed: %d\n', length(satStates));
    
    % Calculate altitude statistics
    allAltitudes = [];
    for i = 1:length(satStates)
        allAltitudes = [allAltitudes; satStates(i).altitude];
    end
    
    fprintf(fid, 'Mean Altitude: %.1f km\n', mean(allAltitudes));
    fprintf(fid, 'Min Altitude: %.1f km\n', min(allAltitudes));
    fprintf(fid, 'Max Altitude: %.1f km\n\n', max(allAltitudes));
    
    fprintf(fid, 'COLLISION ANALYSIS RESULTS\n');
    fprintf(fid, 'Critical Collision Events: %d\n', length(collisionEvents));
    fprintf(fid, 'Close Approach Events: %d\n', length(closestApproaches));
    
    if ~isempty(collisionEvents)
        fprintf(fid, '\nHIGH-RISK COLLISION EVENTS (Top 5):\n');
        [~, sortIdx] = sort([collisionEvents.riskScore], 'descend');
        for k = 1:min(5, length(collisionEvents))
            idx = sortIdx(k);
            evt = collisionEvents(idx);
            fprintf(fid, '  %d. %s <-> %s\n', k, evt.satellite1, evt.satellite2);
            fprintf(fid, '     Time: %s | Distance: %.3f km | Risk: %.2f%%\n', ...
                datestr(evt.time, 'HH:MM:SS'), evt.minDistance, evt.riskScore * 100);
        end
    end
    
    fprintf(fid, '\nGenerated: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
    
    fclose(fid);
    fprintf('[export] Summary report saved to: %s\n', outputFile);
    
end
