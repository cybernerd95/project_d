function [collisionEvents, riskScores, closestApproaches] = ...
    collisionDetection(satStates, config)
    % COLLISIONDETECTION Detect potential collisions and close approaches
    %
    % Analyzes satellite trajectories to identify collision events and
    % close approaches with risk scoring
    %
    % INPUT:
    %   satStates - Structure array with satellite state data
    %   config    - Configuration object
    %
    % OUTPUT:
    %   collisionEvents   - Structure array of collision events
    %   riskScores        - (N x N) matrix of risk scores
    %   closestApproaches - Structure array of close approaches
    
    fprintf('[collision] Starting collision detection analysis...\n');
    fprintf('[collision] Analyzing %d satellites\n', length(satStates));
    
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
    
    riskScores = zeros(numSats, numSats);
    
    eventCount = 0;
    approachCount = 0;
    
    % Analyze all satellite pairs
    for i = 1:numSats
        for j = i+1:numSats
            pos1 = satStates(i).position;
            pos2 = satStates(j).position;
            vel1 = satStates(i).velocity;
            vel2 = satStates(j).velocity;
            times = satStates(i).time;
            
            % Calculate distances
            distances = sqrt(sum((pos1 - pos2).^2, 2));
            [minDist, minIdx] = min(distances);
            minTime = times(minIdx);
            
            % Calculate relative velocity
            relVel1 = vel1(minIdx, :);
            relVel2 = vel2(minIdx, :);
            relVelocity = norm(relVel1 - relVel2);
            
            % Time to closest approach (minutes)
            timeToClosestApproach = (minTime - times(1)) * 1440;
            
            % Calculate risk score
            riskScore = calculateRiskScore(minDist, relVelocity, config);
            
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
            
            % Check if close approach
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
                approachCount = approachCount + 1;
                
                approach = struct(...
                    'satellite1', satStates(i).name, ...
                    'satellite2', satStates(j).name, ...
                    'time', minTime, ...
                    'distance', minDist, ...
                    'riskScore', riskScore);
                
                closestApproaches(approachCount) = approach;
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
    
end

function riskScore = calculateRiskScore(distance, relativeVelocity, config)
    % CALCULATERISKSCORE Calculate collision risk score
    
    if distance < 0
        distance = 0;
    end
    if relativeVelocity < 0
        relativeVelocity = 0;
    end
    
    switch config.riskScoringMethod
        case 'distance'
            sigma = config.maxSafeDistance / 3;
            riskScore = exp(-(distance^2) / (2 * sigma^2));
            
        case 'velocity'
            sigma = 10;
            riskScore = 1 - exp(-(relativeVelocity^2) / (sigma^2));
            
        case 'hybrid'
            sigma_dist = config.maxSafeDistance / 3;
            sigma_vel = 10;
            
            riskDistComponent = exp(-(distance^2) / (2 * sigma_dist^2));
            riskVelComponent = 1 - exp(-(relativeVelocity^2) / (sigma_vel^2));
            
            riskScore = config.riskWeightDistance * riskDistComponent + ...
                        config.riskWeightVelocity * riskVelComponent;
            
        otherwise
            sigma_dist = config.maxSafeDistance / 3;
            sigma_vel = 10;
            
            riskDistComponent = exp(-(distance^2) / (2 * sigma_dist^2));
            riskVelComponent = 1 - exp(-(relativeVelocity^2) / (sigma_vel^2));
            
            riskScore = config.riskWeightDistance * riskDistComponent + ...
                        config.riskWeightVelocity * riskVelComponent;
    end
    
    riskScore = max(0, min(1, riskScore));
    
end
