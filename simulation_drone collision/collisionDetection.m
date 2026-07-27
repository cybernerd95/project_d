function [collisionEvents, riskScores, closestApproaches] = ...
    collisionDetection(satStates, config)
    % COLLISIONDETECTION Detect potential collisions and close approaches
    %
    % This function analyzes satellite trajectories to identify:
    % 1. Potential collision events (distance < collisionThreshold)
    % 2. Close approach events (distance < closeApproachThreshold)
    % 3. Risk scores for each potential collision
    %
    % Risk Scoring Methodology:
    % Risk is calculated based on:
    % - Distance between satellites: Closer = higher risk
    % - Relative velocity: Higher velocity = higher impact risk
    % - Time-to-collision: Shorter time = higher risk
    % - Collision probability: Estimated based on trajectory uncertainty
    %
    % The risk score ranges from 0 (no risk) to 1 (imminent collision)
    %
    % Risk Calculation (Hybrid Method):
    % risk = w_dist * risk_distance + w_vel * risk_velocity
    % where:
    %   w_dist, w_vel = weights from config
    %   risk_distance = exp(-distance^2 / (2 * sigma_distance^2))
    %   risk_velocity = 1 - exp(-relative_velocity^2 / sigma_velocity^2)
    %
    % INPUT:
    %   satStates - Structure array with satellite state data:
    %       .name      - Satellite name (string)
    %       .position  - (N x 3) position in ECI coordinates (km)
    %       .velocity  - (N x 3) velocity in ECI coordinates (km/s)
    %       .time      - (N x 1) time array (datenum format)
    %       .altitude  - (N x 1) altitude above Earth (km)
    %   config    - Configuration object with:
    %       .collisionThreshold      - Distance threshold for collision (km)
    %       .closeApproachThreshold  - Distance threshold for close approach (km)
    %       .riskScoringMethod       - Scoring method: 'distance', 'velocity', 'hybrid'
    %       .riskScoreThreshold      - Minimum risk score to report
    %       .riskWeightDistance      - Weight for distance component
    %       .riskWeightVelocity      - Weight for velocity component
    %       .maxSafeDistance         - Distance beyond which risk is minimal (km)
    %
    % OUTPUT:
    %   collisionEvents   - Structure array with fields:
    %       .satellite1      - First satellite name
    %       .satellite2      - Second satellite name
    %       .time            - Time of closest approach (datenum)
    %       .minDistance     - Minimum distance (km)
    %       .riskScore       - Risk score (0-1)
    %       .timeToCollision - Time to closest approach (minutes)
    %       .relativeVel     - Relative velocity at closest approach (km/s)
    %   riskScores        - (N x N) matrix of risk scores for all satellite pairs
    %   closestApproaches - Structure array with all close approaches
    %                       (both collision events and close approach events)
    %
    % USAGE:
    %   [collisions, risks, approaches] = collisionDetection(satStates, config);
    %   % Display high-risk collisions:
    %   highRisk = collisions([collisions.riskScore] > 0.5);
    %   % Access closest approach information:
    %   minDistances = [approaches.distance];
    %
    % Author: Space Situational Awareness Team
    % Version: 1.0
    
    fprintf('[collision] Starting collision detection analysis...\n');
    fprintf('[collision] Analyzing %d satellites\n', length(satStates));
    
    % Validate inputs
    if isempty(satStates)
        error('collisionDetection:EmptyStates', 'Satellite states array is empty');
    end
    
    numSats = length(satStates);
    numTimeSteps = size(satStates(1).position, 1);
    
    fprintf('[collision] Time steps to analyze: %d\n', numTimeSteps);
    
    % Preallocate output structures
    collisionEvents = struct('satellite1', {}, 'satellite2', {}, 'time', {}, ...
        'minDistance', {}, 'riskScore', {}, 'timeToCollision', {}, 'relativeVel', {});
    closestApproaches = struct('satellite1', {}, 'satellite2', {}, 'time', {}, ...
        'distance', {}, 'riskScore', {});
    
    % Preallocate risk score matrix
    riskScores = zeros(numSats, numSats);
    
    % Physical constants
    earthRadius = 6371; % km
    
    % Analyze all satellite pairs
    eventCount = 0;
    approachCount = 0;
    
    for i = 1:numSats
        for j = i+1:numSats
            % Get satellite states
            pos1 = satStates(i).position;
            pos2 = satStates(j).position;
            vel1 = satStates(i).velocity;
            vel2 = satStates(j).velocity;
            times = satStates(i).time;
            
            % Calculate distance between satellites at each time step
            distances = sqrt(sum((pos1 - pos2).^2, 2));
            
            % Find minimum distance
            [minDist, minIdx] = min(distances);
            minTime = times(minIdx);
            
            % Calculate relative velocity at closest approach
            relVel1 = vel1(minIdx, :);
            relVel2 = vel2(minIdx, :);
            relVelocity = norm(relVel1 - relVel2);
            
            % Time to closest approach (minutes)
            timeToClosestApproach = (minTime - times(1)) * 1440; % Convert to minutes
            
            % Calculate risk score
            riskScore = calculateRiskScore(minDist, relVelocity, config);
            
            % Store in risk matrix
            riskScores(i, j) = riskScore;
            riskScores(j, i) = riskScore;
            
            % Check if collision event
            if minDist <= config.collisionThreshold
                eventCount = eventCount + 1;
                
                event = struct(...
                    'satellite1', satStates(i).name, ...
                    'satellite2', satStates(j).name, ...
                    'time', minTime, ...
                    'minDistance', minDist, ...
                    'riskScore', riskScore, ...
                    'timeToCollision', timeToClosestApproach, ...
                    'relativeVel', relVelocity);
                
                collisionEvents(eventCount) = event;
                
                fprintf('[collision] COLLISION ALERT: %s <-> %s at %.3f km (risk: %.2f%%)\n', ...
                    satStates(i).name, satStates(j).name, minDist, riskScore * 100);
            end
            
            % Check if close approach event
            if minDist <= config.closeApproachThreshold && minDist > config.collisionThreshold
                approachCount = approachCount + 1;
                
                approach = struct(...
                    'satellite1', satStates(i).name, ...
                    'satellite2', satStates(j).name, ...
                    'time', minTime, ...
                    'distance', minDist, ...
                    'riskScore', riskScore);
                
                closestApproaches(approachCount) = approach;
                
                if riskScore > config.riskScoreThreshold
                    fprintf('[collision] CLOSE APPROACH: %s <-> %s at %.3f km (risk: %.2f%%)\n', ...
                        satStates(i).name, satStates(j).name, minDist, riskScore * 100);
                end
            elseif minDist <= config.closeApproachThreshold
                % Also add collisions to closestApproaches
                approachCount = approachCount + 1;
                
                approach = struct(...
                    'satellite1', satStates(i).name, ...
                    'satellite2', satStates(j).name, ...
                    'time', minTime, ...
                    'distance', minDist, ...
                    'riskScore', riskScore);
                
                closestApproaches(approachCount) = approach;
            end
            
            % Progress indicator
            totalPairs = numSats * (numSats - 1) / 2;
            currentPair = i * (i - 1) / 2 + j;
            if mod(currentPair, max(1, round(totalPairs / 20))) == 0
                fprintf('[collision] %.0f%% complete\n', 100 * currentPair / totalPairs);
            end
        end
    end
    
    % Summary
    fprintf('[collision] \n');
    fprintf('[collision] ===== COLLISION DETECTION SUMMARY =====\n');
    fprintf('[collision] Total satellite pairs analyzed: %d\n', numSats * (numSats - 1) / 2);
    fprintf('[collision] Collision events detected: %d\n', length(collisionEvents));
    fprintf('[collision] Close approach events: %d\n', length(closestApproaches));
    fprintf('[collision] ==========================================\n');
    
    % Display high-risk events
    if ~isempty(collisionEvents)
        fprintf('[collision] \n[collision] HIGH-RISK COLLISION EVENTS (sorted by risk):\n');
        
        % Sort by risk score (descending)
        [~, sortIdx] = sort([collisionEvents.riskScore], 'descend');
        
        displayCount = min(10, length(collisionEvents));
        for k = 1:displayCount
            idx = sortIdx(k);
            evt = collisionEvents(idx);
            timeStr = datetime(evt.time, 'ConvertFrom', 'datenum', 'Format', 'HH:mm:ss');
            fprintf('[collision]   %d. %s <-> %s\n', k, evt.satellite1, evt.satellite2);
            fprintf('[collision]      Time: %s | Distance: %.3f km | Risk: %.2f%%\n', ...
                timeStr, evt.minDistance, evt.riskScore * 100);
            fprintf('[collision]      Rel. Velocity: %.3f km/s\n', evt.relativeVel);
        end
    end
    
    % Display most critical close approaches
    if ~isempty(closestApproaches) && isempty(collisionEvents)
        fprintf('[collision] \n[collision] TOP CLOSE APPROACHES (sorted by risk):\n');
        
        % Sort by risk score (descending)
        [~, sortIdx] = sort([closestApproaches.riskScore], 'descend');
        
        displayCount = min(5, length(closestApproaches));
        for k = 1:displayCount
            idx = sortIdx(k);
            approach = closestApproaches(idx);
            timeStr = datetime(approach.time, 'ConvertFrom', 'datenum', 'Format', 'HH:mm:ss');
            fprintf('[collision]   %d. %s <-> %s\n', k, approach.satellite1, approach.satellite2);
            fprintf('[collision]      Time: %s | Distance: %.3f km | Risk: %.2f%%\n', ...
                timeStr, approach.distance, approach.riskScore * 100);
        end
    end
    
end

%% NESTED FUNCTION: Calculate Risk Score
function riskScore = calculateRiskScore(distance, relativeVelocity, config)
    % CALCULATERISKSCORE Calculate collision risk score
    %
    % INPUT:
    %   distance           - Distance between satellites (km)
    %   relativeVelocity   - Relative velocity (km/s)
    %   config             - Configuration object
    %
    % OUTPUT:
    %   riskScore          - Risk score (0-1)
    
    % Ensure valid inputs
    if distance < 0
        distance = 0;
    end
    if relativeVelocity < 0
        relativeVelocity = 0;
    end
    
    % Scoring method determines calculation
    switch config.riskScoringMethod
        case 'distance'
            % Risk based purely on distance
            % Exponential decay with distance
            sigma = config.maxSafeDistance / 3; % 99.7% of risk beyond maxSafeDistance
            riskScore = exp(-(distance^2) / (2 * sigma^2));
            
        case 'velocity'
            % Risk based purely on relative velocity
            % High relative velocity = higher impact risk
            sigma = 10; % km/s characteristic velocity
            riskScore = 1 - exp(-(relativeVelocity^2) / (sigma^2));
            
        case 'hybrid'
            % Combined risk from distance and velocity
            % Default method
            sigma_dist = config.maxSafeDistance / 3;
            sigma_vel = 10;
            
            riskDistComponent = exp(-(distance^2) / (2 * sigma_dist^2));
            riskVelComponent = 1 - exp(-(relativeVelocity^2) / (sigma_vel^2));
            
            riskScore = config.riskWeightDistance * riskDistComponent + ...
                        config.riskWeightVelocity * riskVelComponent;
            
        otherwise
            % Default to hybrid if method not recognized
            sigma_dist = config.maxSafeDistance / 3;
            sigma_vel = 10;
            
            riskDistComponent = exp(-(distance^2) / (2 * sigma_dist^2));
            riskVelComponent = 1 - exp(-(relativeVelocity^2) / (sigma_vel^2));
            
            riskScore = config.riskWeightDistance * riskDistComponent + ...
                        config.riskWeightVelocity * riskVelComponent;
    end
    
    % Clamp risk score to [0, 1]
    riskScore = max(0, min(1, riskScore));
    
end
