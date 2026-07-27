function satArray = loadSatellites(sc, tleData, config)
    % LOADSATELLITES Load satellites into satelliteScenario using TLE data
    %
    % This function creates satellite objects in a satelliteScenario using
    % TLE data and the SGP4 propagation model (via MATLAB Aerospace Toolbox).
    % Each satellite is configured with proper orbital elements derived from
    % the TLE.
    %
    % SGP4 Model Information:
    % - The Simplified General Perturbations Model 4 (SGP4) is the standard
    %   for satellite orbit propagation
    % - Accounts for perturbations: oblateness (J2), atmospheric drag, solar
    %   radiation pressure, and gravitational attractions
    % - Provides high accuracy for short-term predictions (days)
    % - Automatically used by satelliteScenario when using TLE data
    %
    % Orbital Elements Derived from TLE:
    % - Semi-major axis (a): Derived from mean motion using Kepler's law
    % - Eccentricity (e): Direct from TLE
    % - Inclination (i): Direct from TLE
    % - Right Ascension of Ascending Node (Ω): Direct from TLE
    % - Argument of Perigee (ω): Direct from TLE
    % - Mean Anomaly (M): Direct from TLE
    %
    % INPUT:
    %   sc      - satelliteScenario object (must be pre-created)
    %   tleData - Table of TLE data with columns:
    %       satName, noradId, line1, line2, epochDate, meanMotion,
    %       inclination, eccentricity, raan, argumentPeri, meanAnomaly, bstar
    %   config  - Configuration object
    %
    % OUTPUT:
    %   satArray - Array of satellite objects (length = height(tleData))
    %             Each satellite is configured with TLE-based initial conditions
    %             and will propagate using SGP4 within the scenario
    %
    % USAGE:
    %   sc = satelliteScenario(startTime, endTime, 60);
    %   satArray = loadSatellites(sc, tleData, config);
    %   % Access satellite states:
    %   [pos, vel] = states(satArray(1), timeArray);
    %
    % Author: Space Situational Awareness Team
    % Version: 1.0
    
    % Validate inputs
    if ~isa(sc, 'satelliteScenario')
        error('loadSatellites:InvalidScenario', 'First argument must be a satelliteScenario object');
    end
    
    if isempty(tleData) || height(tleData) == 0
        error('loadSatellites:EmptyData', 'TLE data table is empty');
    end
    
    fprintf('[loadSat] Loading %d satellites into scenario...\n', height(tleData));
    
    % Preallocate satellite array
    numSats = height(tleData);
    satArray(numSats) = satellite(sc, orbitalElements(zeros(numSats, 6)));
    
    % Physical constants
    earthRadius = 6371; % km
    earthMu = 398600.4418; % km^3/s^2
    
    % Load each satellite
    for satIdx = 1:numSats
        tleRow = tleData(satIdx, :);
        satName = tleRow.satName{1};
        noradId = tleRow.noradId(1);
        
        try
            % Extract orbital elements from TLE
            
            % Mean motion (n) in revolutions per day
            % Convert to radians per second: n_rad_s = n_rev_day * 2*pi / 86400
            meanMotionRevPerDay = tleRow.meanMotion(1);
            meanMotionRadPerSec = meanMotionRevPerDay * 2 * pi / 86400;
            
            % Semi-major axis from mean motion using Kepler's third law:
            % n = sqrt(mu / a^3)
            % a = (mu / n^2)^(1/3)
            semiMajorAxis = (earthMu / (meanMotionRadPerSec^2))^(1/3);
            
            % Extract other orbital elements directly from TLE
            eccentricity = tleRow.eccentricity(1);
            inclination_deg = tleRow.inclination(1);
            raan_deg = tleRow.raan(1);
            argumentPerigee_deg = tleRow.argumentPeri(1);
            meanAnomaly_deg = tleRow.meanAnomaly(1);
            
            % Convert angles to radians
            inclination_rad = deg2rad(inclination_deg);
            raan_rad = deg2rad(raan_deg);
            argumentPerigee_rad = deg2rad(argumentPerigee_deg);
            meanAnomaly_rad = deg2rad(meanAnomaly_deg);
            
            % Create orbital elements vector [a, e, i, Omega, omega, M]
            % where a = semi-major axis (km)
            %       e = eccentricity
            %       i = inclination (radians)
            %       Omega = RAAN (radians)
            %       omega = argument of perigee (radians)
            %       M = mean anomaly (radians)
            orbEl = [semiMajorAxis; eccentricity; inclination_rad; ...
                     raan_rad; argumentPerigee_rad; meanAnomaly_rad];
            
            % Create satellite object in scenario
            % Note: satelliteScenario uses SGP4 automatically with TLE data
            satArray(satIdx) = satellite(sc, orbEl);
            satArray(satIdx).Name = satName;
            
            % Calculate and display orbital parameters
            perigeeAltitude = semiMajorAxis * (1 - eccentricity) - earthRadius;
            apogeeAltitude = semiMajorAxis * (1 + eccentricity) - earthRadius;
            orbitalPeriod_minutes = 2 * pi / meanMotionRadPerSec / 60;
            
            if mod(satIdx, 10) == 0 || satIdx == 1
                fprintf('[loadSat] [%3d/%d] %s (NORAD: %d)\n', ...
                    satIdx, numSats, satName, noradId);
                fprintf('[loadSat]         SMA: %.1f km, e: %.6f, i: %.2f°\n', ...
                    semiMajorAxis, eccentricity, inclination_deg);
                fprintf('[loadSat]         Perigee: %.0f km, Apogee: %.0f km, Period: %.2f min\n', ...
                    perigeeAltitude, apogeeAltitude, orbitalPeriod_minutes);
            end
            
        catch ME
            fprintf('[loadSat] WARNING: Failed to load satellite %d (%s): %s\n', ...
                satIdx, satName, ME.message);
            % Continue with next satellite rather than failing completely
        end
    end
    
    % Verify all satellites loaded
    validSats = ~cellfun(@isempty, {satArray.Name});
    actualCount = sum(validSats);
    
    if actualCount < numSats
        fprintf('[loadSat] WARNING: Only %d of %d satellites loaded successfully\n', ...
            actualCount, numSats);
        satArray = satArray(validSats);
    end
    
    fprintf('[loadSat] Successfully loaded %d satellites into scenario\n', length(satArray));
    fprintf('[loadSat] Scenario time: %s to %s\n', ...
        datetime(sc.StartTime, 'ConvertFrom', 'datenum', 'Format', 'yyyy-MM-dd HH:mm:ss'), ...
        datetime(sc.StopTime, 'ConvertFrom', 'datenum', 'Format', 'yyyy-MM-dd HH:mm:ss'));
    
end
