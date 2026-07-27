%% HELPER FUNCTIONS FOR SPACE SITUATIONAL AWARENESS SYSTEM

function [futurePos, futureVel] = predictOrbit(satState, futureTime)
    % PREDICTEORBIT Predict satellite position at a future time
    
    t_data = satState.time;
    t_start = t_data(1);
    t_end = t_data(end);
    
    if futureTime < t_start
        warning('predictOrbit:PastTime', 'Future time is before analysis start.');
        futurePos = satState.position(1, :)';
        futureVel = satState.velocity(1, :)';
        return;
    end
    
    if futureTime <= t_end
        futurePos = interp1(t_data, satState.position, futureTime, 'spline')';
        futureVel = interp1(t_data, satState.velocity, futureTime, 'spline')';
    else
        timeAhead = (futureTime - t_end) * 86400;
        futurePos = (satState.position(end, :) + ...
                     satState.velocity(end, :) * timeAhead)';
        futureVel = satState.velocity(end, :)';
    end
    
end

function [minDist, minTime, relVel] = calculateClosestApproach(sat1State, sat2State, timeArray)
    % CALCULATECLOSESTAPPROACH Find closest approach between two satellites
    
    if ~exist('timeArray', 'var') || isempty(timeArray)
        timeArray = sat1State.time;
    end
    
    pos1 = sat1State.position;
    pos2 = sat2State.position;
    
    if length(timeArray) ~= length(sat1State.time)
        pos1 = interp1(sat1State.time, pos1, timeArray, 'spline');
        pos2 = interp1(sat2State.time, pos2, timeArray, 'spline');
    end
    
    distances = sqrt(sum((pos1 - pos2).^2, 2));
    [minDist, minIdx] = min(distances);
    minTime = timeArray(minIdx);
    
    vel1 = interp1(sat1State.time, sat1State.velocity, minTime, 'spline');
    vel2 = interp1(sat2State.time, sat2State.velocity, minTime, 'spline');
    relVel = norm(vel1 - vel2);
    
end

function T = orbitalPeriod(semiMajorAxis)
    % ORBITALPERIOD Calculate orbital period from semi-major axis
    
    mu = 398600.4418;
    T_seconds = 2 * pi * sqrt((semiMajorAxis^3) / mu);
    T = T_seconds / 60;
    
end

function nu = eccentricityToTrueAnomaly(E, e)
    % ECCENTRICITYTOTRUEANLMALY Convert eccentric anomaly to true anomaly
    
    nu = 2 * atan2(sqrt(1 + e) * sin(E/2), sqrt(1 - e) * cos(E/2));
    nu = mod(nu, 2*pi);
    
end

function nu = meanAnomalyToTrueAnomaly(M, e)
    % MEANANOMALYTOTRUEANOMALY Convert mean anomaly to true anomaly
    
    E = M;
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
    
    nu = eccentricityToTrueAnomaly(E, e);
    
end

function dateStr = formatDateTime(datenum_val, format)
    % FORMATDATETIME Convert datenum to formatted string
    
    if ~exist('format', 'var') || isempty(format)
        format = 'yyyy-MM-dd HH:mm:ss';
    end
    
    dt = datetime(datenum_val, 'ConvertFrom', 'datenum');
    dateStr = char(dt.Format(format));
    
end

function exportResults(satStates, collisionEvents, closestApproaches, config)
    % EXPORTRESULTS Export all analysis results to CSV files
    
    fprintf('[export] Exporting results...\n');
    
    if ~exist(config.outputDir, 'dir')
        mkdir(config.outputDir);
    end
    
    if config.exportCSV
        exportSatellitePositionsCSV(satStates, config);
        
        if ~isempty(collisionEvents)
            exportCollisionEventsCSV(collisionEvents, config);
        end
        
        if ~isempty(closestApproaches)
            exportClosestApproachesCSV(closestApproaches, config);
        end
    end
    
    exportSummaryReport(satStates, collisionEvents, closestApproaches, config);
    
    fprintf('[export] Results exported to: %s\n', config.outputDir);
    
end

function exportSatellitePositionsCSV(satStates, config)
    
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

function exportCollisionEventsCSV(collisionEvents, config)
    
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

function exportClosestApproachesCSV(closestApproaches, config)
    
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

function exportSummaryReport(satStates, collisionEvents, closestApproaches, config)
    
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
    fprintf(fid, 'Close Approach Threshold: %.2f km\n\n', config.closeApproachThreshold);
    
    fprintf(fid, 'SATELLITE STATISTICS\n');
    fprintf(fid, 'Total Satellites Analyzed: %d\n', length(satStates));
    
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
