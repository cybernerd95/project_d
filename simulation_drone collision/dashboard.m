function dashboard(satStates, collisionEvents, closestApproaches, config, sc)
    % DASHBOARD Display comprehensive dashboard of SSA system status
    %
    % This function creates a multi-panel MATLAB figure displaying:
    % 1. System status overview
    % 2. Collision/close approach events with risk levels
    % 3. Altitude distribution of analyzed satellites
    % 4. Risk score heatmap
    % 5. Time-based collision event timeline
    %
    % The dashboard provides an at-a-glance view of potential collision risks
    % and key system statistics.
    %
    % INPUT:
    %   satStates       - Structure array with satellite state data
    %   collisionEvents - Structure array of collision events
    %   closestApproaches - Structure array of close approach events
    %   config          - Configuration object
    %   sc              - satelliteScenario object
    %
    % OUTPUT:
    %   None (figure is displayed)
    %
    % USAGE:
    %   dashboard(satStates, collisionEvents, closestApproaches, config, sc);
    %
    % Author: Space Situational Awareness Team
    % Version: 1.0
    
    % Create figure
    dashboardFig = figure('Name', 'Space Situational Awareness Dashboard', ...
        'NumberTitle', 'off', ...
        'Position', [100, 100, 1600, 900]);
    
    % Set background color
    set(dashboardFig, 'Color', [0.15, 0.15, 0.15]);
    
    fprintf('[dashboard] Creating system dashboard...\n');
    
    % Create tiles layout
    tiledlayout(2, 3, 'Padding', 'compact', 'TileSpacing', 'compact');
    
    % ===== PANEL 1: System Status Overview =====
    nexttile(1);
    displaySystemStatus(satStates, collisionEvents, closestApproaches, config, sc);
    
    % ===== PANEL 2: Collision Events Timeline =====
    nexttile(2);
    displayCollisionTimeline(collisionEvents);
    
    % ===== PANEL 3: Risk Score Distribution =====
    nexttile(3);
    displayRiskDistribution(collisionEvents, closestApproaches);
    
    % ===== PANEL 4: Altitude Distribution =====
    nexttile(4);
    displayAltitudeDistribution(satStates);
    
    % ===== PANEL 5: High-Risk Events Table =====
    nexttile(5);
    displayHighRiskTable(collisionEvents, closestApproaches);
    
    % ===== PANEL 6: Orbital Element Scatter =====
    nexttile(6);
    displayOrbitalElements(satStates);
    
    % Add overall title
    sgtitle('Space Situational Awareness System - Real-Time Dashboard', ...
        'FontSize', 16, 'FontWeight', 'bold', 'Color', [0.2, 0.8, 1.0]);
    
    % Adjust figure properties
    set(dashboardFig, 'Resize', 'on');
    
    fprintf('[dashboard] Dashboard display complete\n');
    fprintf('[dashboard] Figure handle: %d\n', dashboardFig.Number);
    
end

%% PANEL 1: System Status Overview
function displaySystemStatus(satStates, collisionEvents, closestApproaches, config, sc)
    % Display text-based system status
    
    % Calculate statistics
    numSatellites = length(satStates);
    
    % Calculate altitude statistics
    altitudes = [];
    for i = 1:numSatellites
        altitudes = [altitudes; satStates(i).altitude];
    end
    meanAltitude = mean(altitudes);
    minAltitude = min(altitudes);
    maxAltitude = max(altitudes);
    
    % Time period
    startTime = datetime(sc.StartTime, 'ConvertFrom', 'datenum');
    endTime = datetime(sc.StopTime, 'ConvertFrom', 'datenum');
    duration = endTime - startTime;
    
    % Create axes for text display
    ax = gca;
    ax.Visible = 'off';
    
    % Format status text
    statusText = sprintf(...
        ['SYSTEM STATUS\n' ...
        '══════════════════════════════════════\n\n' ...
        'COVERAGE AREA\n' ...
        'Satellites Tracked:          %d\n' ...
        'Analysis Period:              %d hours\n' ...
        'Time Resolution:              %d seconds\n\n' ...
        'ORBITAL STATISTICS\n' ...
        'Mean Altitude:                %.1f km\n' ...
        'Min Altitude:                 %.1f km\n' ...
        'Max Altitude:                 %.1f km\n\n' ...
        'COLLISION ANALYSIS\n' ...
        'Critical Collisions:          %d\n' ...
        'Close Approaches:             %d\n' ...
        'Collision Threshold:          %.2f km\n' ...
        'Close Approach Threshold:     %.2f km\n\n' ...
        'STATUS\n' ...
        'Overall Risk Level:           %s\n' ...
        'System Status:                OPERATIONAL\n'], ...
        numSatellites, ...
        hours(duration), ...
        config.timeStep, ...
        meanAltitude, minAltitude, maxAltitude, ...
        length(collisionEvents), length(closestApproaches), ...
        config.collisionThreshold, config.closeApproachThreshold, ...
        getRiskLevel([collisionEvents.riskScore]));
    
    % Display text
    text(0.05, 0.95, statusText, ...
        'VerticalAlignment', 'top', ...
        'HorizontalAlignment', 'left', ...
        'FontName', 'Monospaced', ...
        'FontSize', 10, ...
        'Color', [0.0, 1.0, 0.0], ...
        'BackgroundColor', [0.05, 0.05, 0.05], ...
        'Margin', 5, ...
        'EdgeColor', [0.2, 0.8, 1.0], ...
        'LineWidth', 2);
    
    set(ax, 'XLim', [0, 1], 'YLim', [0, 1]);
    title('System Status', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
end

%% PANEL 2: Collision Events Timeline
function displayCollisionTimeline(collisionEvents)
    % Display collision events over time
    
    ax = gca;
    
    if isempty(collisionEvents)
        text(0.5, 0.5, 'NO COLLISION EVENTS DETECTED', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.0, 1.0, 0.0]);
        set(ax, 'XLim', [0, 1], 'YLim', [0, 1]);
        ax.Visible = 'off';
        title('Collision Events Timeline', 'Color', [0.2, 0.8, 1.0], ...
            'FontWeight', 'bold', 'FontSize', 12);
        return;
    end
    
    % Convert times to hours from start
    startTime = min([collisionEvents.time]);
    times = ([collisionEvents.time] - startTime) * 24; % Convert to hours
    riskScores = [collisionEvents.riskScore] * 100; % Convert to percentage
    
    % Create scatter plot
    colors = riskScores;
    scatter(times, riskScores, 200, colors, 'filled', 'MarkerEdgeColor', 'white', 'LineWidth', 1.5);
    colormap(ax, 'hot');
    colorbar(ax, 'Label', 'Risk Score (%)');
    
    hold on;
    plot(times, riskScores, 'w--', 'LineWidth', 1, 'Alpha', 0.3);
    hold off;
    
    set(ax, 'Color', [0.1, 0.1, 0.1]);
    set(ax, 'XColor', [0.5, 0.5, 0.5], 'YColor', [0.5, 0.5, 0.5]);
    set(ax, 'GridColor', [0.3, 0.3, 0.3]);
    grid on; grid minor;
    
    xlabel('Time (hours from start)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    ylabel('Risk Score (%)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    title('Collision Events Timeline', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
end

%% PANEL 3: Risk Score Distribution
function displayRiskDistribution(collisionEvents, closestApproaches)
    % Display histogram of risk scores
    
    ax = gca;
    
    % Combine all risks
    allRisks = [];
    if ~isempty(collisionEvents)
        allRisks = [allRisks, [collisionEvents.riskScore] * 100];
    end
    if ~isempty(closestApproaches)
        allRisks = [allRisks, [closestApproaches.riskScore] * 100];
    end
    
    if isempty(allRisks)
        text(0.5, 0.5, 'NO EVENTS DETECTED', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontSize', 12, 'FontWeight', 'bold', 'Color', [0.0, 1.0, 0.0]);
        set(ax, 'XLim', [0, 1], 'YLim', [0, 1]);
        ax.Visible = 'off';
        title('Risk Score Distribution', 'Color', [0.2, 0.8, 1.0], ...
            'FontWeight', 'bold', 'FontSize', 12);
        return;
    end
    
    % Create histogram
    h = histogram(allRisks, 20, 'FaceColor', [1.0, 0.2, 0.2], ...
        'EdgeColor', [1.0, 1.0, 1.0], 'LineWidth', 1.5, 'FaceAlpha', 0.7);
    
    set(ax, 'Color', [0.1, 0.1, 0.1]);
    set(ax, 'XColor', [0.5, 0.5, 0.5], 'YColor', [0.5, 0.5, 0.5]);
    set(ax, 'GridColor', [0.3, 0.3, 0.3]);
    grid on;
    
    xlabel('Risk Score (%)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    ylabel('Count', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    title('Risk Score Distribution', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
    % Add statistics
    meanRisk = mean(allRisks);
    medianRisk = median(allRisks);
    xline(meanRisk, 'Color', [0.0, 1.0, 0.0], 'LineWidth', 2, 'Label', sprintf('Mean: %.1f%%', meanRisk));
    
end

%% PANEL 4: Altitude Distribution
function displayAltitudeDistribution(satStates)
    % Display altitude distribution of satellites
    
    ax = gca;
    
    % Extract altitudes at first time step
    altitudes = [];
    for i = 1:length(satStates)
        altitudes = [altitudes; satStates(i).altitude(1)];
    end
    
    % Create histogram
    h = histogram(altitudes, 30, 'FaceColor', [0.2, 0.6, 1.0], ...
        'EdgeColor', [1.0, 1.0, 1.0], 'LineWidth', 1.5, 'FaceAlpha', 0.7);
    
    set(ax, 'Color', [0.1, 0.1, 0.1]);
    set(ax, 'XColor', [0.5, 0.5, 0.5], 'YColor', [0.5, 0.5, 0.5]);
    set(ax, 'GridColor', [0.3, 0.3, 0.3]);
    grid on;
    
    xlabel('Altitude (km)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    ylabel('Count', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    title('Altitude Distribution', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
    % Add statistics
    meanAltitude = mean(altitudes);
    xline(meanAltitude, 'Color', [1.0, 1.0, 0.0], 'LineWidth', 2, ...
        'Label', sprintf('Mean: %.0f km', meanAltitude));
    
end

%% PANEL 5: High-Risk Events Table
function displayHighRiskTable(collisionEvents, closestApproaches)
    % Display table of high-risk events
    
    ax = gca;
    ax.Visible = 'off';
    
    % Combine events and sort by risk
    allEvents = [];
    eventTypes = {};
    
    if ~isempty(collisionEvents)
        for i = 1:length(collisionEvents)
            allEvents = [allEvents; collisionEvents(i).riskScore];
            eventTypes{i} = 'COLLISION';
        end
    end
    
    if ~isempty(closestApproaches)
        startIdx = length(allEvents) + 1;
        for i = 1:length(closestApproaches)
            allEvents = [allEvents; closestApproaches(i).riskScore];
            eventTypes{startIdx + i - 1} = 'APPROACH';
        end
    end
    
    if isempty(allEvents)
        text(0.5, 0.5, 'NO HIGH-RISK EVENTS', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontSize', 12, 'FontWeight', 'bold', 'Color', [0.0, 1.0, 0.0]);
        set(ax, 'XLim', [0, 1], 'YLim', [0, 1]);
        title('High-Risk Events', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
        return;
    end
    
    % Sort by risk (descending)
    [sortedRisks, sortIdx] = sort(allEvents, 'descend');
    
    % Display top 10 events
    tableText = sprintf('HIGH-RISK EVENTS (Top 10)\n════════════════════════════\n\n');
    
    displayCount = min(10, length(sortIdx));
    for k = 1:displayCount
        idx = sortIdx(k);
        if idx <= length(collisionEvents)
            evt = collisionEvents(idx);
            typeStr = 'COLLISION';
            minDist = evt.minDistance;
        else
            approachIdx = idx - length(collisionEvents);
            evt = closestApproaches(approachIdx);
            typeStr = 'APPROACH';
            minDist = evt.distance;
        end
        
        tableText = sprintf('%s%d. [%s] %s <-> %s\n', tableText, k, typeStr, evt.satellite1, evt.satellite2);
        tableText = sprintf('%s    Risk: %.1f%% | Distance: %.2f km\n\n', tableText, ...
            sortedRisks(k) * 100, minDist);
    end
    
    text(0.05, 0.95, tableText, ...
        'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', ...
        'FontName', 'Monospaced', 'FontSize', 9, ...
        'Color', [1.0, 0.3, 0.3], ...
        'BackgroundColor', [0.05, 0.05, 0.05], ...
        'Margin', 5, 'EdgeColor', [1.0, 0.2, 0.2], 'LineWidth', 2);
    
    set(ax, 'XLim', [0, 1], 'YLim', [0, 1]);
    title('High-Risk Events', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
end

%% PANEL 6: Orbital Elements Scatter
function displayOrbitalElements(satStates)
    % Display scatter of orbital inclinations vs altitudes
    
    ax = gca;
    
    % Extract orbital data
    altitudes = [];
    inclinations = [];
    satNames = {};
    
    for i = 1:length(satStates)
        altitudes = [altitudes; satStates(i).altitude(1)];
        % Estimate inclination from position data
        pos = satStates(i).position(1, :);
        inclination = abs(asin(pos(3) / norm(pos))) * 180 / pi;
        inclinations = [inclinations; inclination];
        satNames{i} = satStates(i).name;
    end
    
    % Create scatter plot with coloring by satellite index
    colors = 1:length(satStates);
    scatter(inclinations, altitudes, 150, colors, 'filled', ...
        'MarkerEdgeColor', 'white', 'LineWidth', 1.5);
    
    colormap(ax, 'parula');
    colorbar(ax, 'Label', 'Satellite Index');
    
    set(ax, 'Color', [0.1, 0.1, 0.1]);
    set(ax, 'XColor', [0.5, 0.5, 0.5], 'YColor', [0.5, 0.5, 0.5]);
    set(ax, 'GridColor', [0.3, 0.3, 0.3]);
    grid on; grid minor;
    
    xlabel('Inclination (degrees)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    ylabel('Altitude (km)', 'Color', [0.7, 0.7, 0.7], 'FontWeight', 'bold');
    title('Orbital Element Distribution', 'Color', [0.2, 0.8, 1.0], 'FontWeight', 'bold', 'FontSize', 12);
    
end

%% HELPER: Get Risk Level String
function riskLevel = getRiskLevel(riskScores)
    % Determine overall risk level from scores
    
    if isempty(riskScores)
        riskLevel = 'LOW (GREEN)';
    else
        maxRisk = max(riskScores);
        if maxRisk >= 0.8
            riskLevel = 'CRITICAL (RED)';
        elseif maxRisk >= 0.5
            riskLevel = 'HIGH (ORANGE)';
        elseif maxRisk >= 0.3
            riskLevel = 'MODERATE (YELLOW)';
        else
            riskLevel = 'LOW (GREEN)';
        end
    end
    
end
